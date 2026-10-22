#!/system/bin/sh
# twrp.modules.loaded can be set before the awinic driver has finished probing,
# so wait for its sysfs node before the HAL chooses its output device.
n=0
while [ ! -e /sys/bus/i2c/drivers/awinic_haptic/1-005a/activate ]; do
    [ "$n" -ge 20 ] && break
    sleep 1
    n=$((n + 1))
done

export LD_PRELOAD=/vendor/lib64/libthreadfix.so
exec /vendor/bin/hw/vendor.xiaomi.hardware.vibratorfeature.service