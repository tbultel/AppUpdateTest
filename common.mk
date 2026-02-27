BUILD_NATIVE=build_native
OPENOCD_INSTALL=${OPENOCD_INSTALL_DIR}/openocd-esp32

ifneq (${ESP32},)
OPENOCD=-DOPENOCD=${OPENOCD_INSTALL}/bin/openocd -DOPENOCD_DEFAULT_PATH=${OPENOCD_INSTALL}/share/openocd/scripts
endif


all: build

.PHONY: build
build:
	west build ${SNIPPET} -b ${BOARD} . -d ${BUILD_DIR} -DDTC_OVERLAY_FILE=${OVERLAY} ${OPENOCD} ${SYSBUILD} -DEXTRA_CONF_FILE=${EXTRACONF}

.PHONY: native
native:
	west build -b native_sim/native/64 . -d ${BUILD_NATIVE} -DDTC_OVERLAY_FILE=boards/native_sim.overlay -DEXTRA_CONF_FILE=boards/native_sim.conf

.PHONY: run
run:
	sudo ./${BUILD_NATIVE}/zephyr/zephyr.exe

.PHONY: flash
flash: build ${MORE_TO_FLASH}
	cd ${BUILD_DIR}; ESPTOOL_PORT=${PORT} west flash ${RUNNER}
ifneq (${ESP32},)
	cd ${BUILD_DIR}; west espressif monitor --port=${PORT}
endif

export SYSBUILD
ifeq (${SYSBUILD},)
BASE_BUILD_DIR=${BUILD_DIR}
else
BASE_BUILD_DIR=${BUILD_DIR}/AppBase
endif
.PHONY: flash_romfs
flash_romfs:
	export ADDR=$$(./webstorage_find_addr.py); cd ${BASE_BUILD_DIR};esptool.py --port=${PORT} -b 921600 write-flash $${ADDR} zephyr/littlefs.bin

.PHONY: monitor
monitor:
	cd ${BUILD_DIR}; ESPTOOL_PORT=${PORT} west espressif monitor --port=${PORT}

# Flash without rebuild and without monitoring
.PHONY: qflash
qflash:
	cd ${BUILD_DIR}; ESPTOOL_PORT=${PORT} west flash

.PHONY: rebuild
rebuild:
	west build -b ${BOARD} . -d ${BUILD_DIR} -p ${OPENOCD}

.PHONY: xconfig
xconfig:
	west build -b ${BOARD} . -d ${BUILD_DIR} -t guiconfig

.PHONY: debug
debug:
	cd ${BUILD_DIR}; west debug

GDB=/home/thierry/.espressif/tools/xtensa-esp-elf-gdb/16.2_20250324/xtensa-esp-elf-gdb/bin/xtensa-esp32s3-elf-gdb
.PHONY: debug2
debug2:
	${GDB} -q -x ${BUILD_DIR}/gdbinit/symbols -x ${BUILD_DIR}/gdbinit/prefix_map -x ${BUILD_DIR}/gdbinit/connect ${BUILD_DIR}/zephyr/zephyr.elf

.PHONY: ram_report
ram_report:
	west build -b ${BOARD} . -d ${BUILD_DIR} -t $@

.PHONY: puncover
puncover:
	west build -b ${BOARD} . -d ${BUILD_DIR} -t $@

.PHONY: clean
clean:
	rm -rf ${BUILD_DIR} ${BUILD_NATIVE}

.PHONY: dis
dis:
	~/zephyr-sdk-0.17.4/xtensa-espressif_esp32s3_zephyr-elf/bin/xtensa-espressif_esp32s3_zephyr-elf-objdump -S ${BUILD_DIR}/zephyr/zephyr.elf > zephyr.asm

.PHONY: certs
certs:
	west build -b ${BOARD} . -d ${BUILD_DIR} -t sample_ca_cert
	west build -b ${BOARD} . -d ${BUILD_DIR} -t sample_server_cert