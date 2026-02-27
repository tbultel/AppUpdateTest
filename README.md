

sudo apt-get install libcap2-bin


sudo setcap 'cap_net_raw,cap_net_admin+eip' `which hcitool`
sudo setcap 'cap_net_raw,cap_net_admin+eip' `which mcumgr`


export PATH=$PATH:$(go env GOPATH)/bin


cd AppUpdateTest
../ZephyrDocker/run_docker.sh

make
or
make -f Makefile.nrf

make flash
or
make -f Makefile.nrf flash
