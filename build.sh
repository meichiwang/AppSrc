#!/bin/bash

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
echo "SCRIPT_DIR: ${SCRIPT_DIR}"
ROOT=$(cd -- "${SCRIPT_DIR}/.." && pwd)
echo "ROOT: ${ROOT}"
IMAGE_PATH=${ROOT}/image
PROFILE_NAME="my_app"
PROFILE_PATH=${SCRIPT_DIR}/${PROFILE_NAME}
echo "PROFILE_PATH: ${PROFILE_PATH}"
BUILD_DATE=$(TZ="Asia/Taipei" date +"%y%m%d%H")
export BUILD_DATE

OP_CMD=$1
cd ${ROOT}
mkdir -p image

function showUsage()
{
	printf "build.sh [CMD] \n"
	printf "CMD: \n"
	printf "\tinit\tInitialize zephyr-os\n"
	printf "\tboot\t\tbuild profile\n"
	return 0
}

if [ "${OP_CMD}" = "init" ]; then
	if [ -f "${PROFILE_PATH}/zephyr-os.revision.app" ]; then
		# remove exist zephyr-os
		[ -d zephyr ] && rm -rf zephyr || echo "old zephyr-os does not exists"
		[ -d modules ] && rm -rf modules || echo "old zephyr deps modules does not exists"
		[ -d tools ] && rm -rf tools || echo "old zephyr deps tools does not exists"
		cp -rf ${PROFILE_PATH}/zephyr-os.revision.app zephyr-os.revision
	else
		echo [ERROR] In ${PROFILE_NAME}/zephyr-os.revision.app does not exists
		exit 1
	fi
	rm -rf .west
	repo=$(cat zephyr-os.revision | grep '#' | awk -F"#" '{print $1}');
	revision=$(cat zephyr-os.revision | grep '#' | awk -F"#" '{print $2}');
	echo "zephyr repo is: "${repo}", and revision is "${revision}
	echo "initialize zephyr deps"
	west init -m ${repo} --mr ${revision}
	if [ $? -ne 0 ]; then
			echo [ERROR] cloning zephyr os fail
			exit 1
	fi
	cp ${SCRIPT_DIR}/west.yml.app ${ROOT}/zephyr/west.yml
	echo "update zephyr needed modules"
	west update
elif [ "${OP_CMD}" = "boot" ]; then
	west build -p always -b rpi_pico my_app -- -DDTC_OVERLAY_FILE=boards/rpi_pico.overlay
	cp ${ROOT}/build/zephyr/zephyr.bin ${IMAGE_PATH}/zephyr_${BUILD_DATE}.bin
	cp ${ROOT}/build/zephyr/zephyr.uf2 ${IMAGE_PATH}/zephyr_${BUILD_DATE}.uf2

else
	showUsage;
fi