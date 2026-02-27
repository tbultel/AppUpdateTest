BUILD_DIR=build_esp32s3

BOARD=adafruit_feather_esp32s3/esp32s3/procpu
PORT=/dev/ttyUSB_ESP32S3_2

OVERLAY=boards/update.overlay

SYSBUILD=--sysbuild

SFTP_HOST=sftp.linatsea.fr
SFTP_PATH=/files

include common.mk

include VERSION

.ONESHELL:
upload: #build
	sftp -i sftp_key ${SFTP_HOST} << EOF
	put ${BUILD_DIR}/AppUpdateTest/zephyr/zephyr.signed.bin files/zephyr-${VERSION_MAJOR}.${VERSION_MINOR}.${PATCHLEVEL}.signed.bin
	EOF
