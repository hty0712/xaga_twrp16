#!/system/bin/sh
# Starts the Xiaomi vibratorfeature HAL so TWRP's AIDL vibrate() works.
SYS=/sys/bus/i2c/drivers/awinic_haptic/1-005a

# twrp.modules.loaded can be set before the awinic driver has finished probing.
n=0
while [ ! -e "$SYS/activate" ]; do
    [ "$n" -ge 20 ] && break
    sleep 1
    n=$((n + 1))
done

LD_PRELOAD=/vendor/lib64/libthreadfix.so \
    /vendor/bin/hw/vendor.xiaomi.hardware.vibratorfeature.service &
hal_pid=$!

# Probing leaves the driver in RTP mode and marks it as playing, which turns
# every later RAM playback into a no-op. Restore RAM mode and clear the state.
n=0
while [ "$n" -lt 4 ] && [ -d "/proc/$hal_pid" ]; do
    sleep 1
    echo 0 > "$SYS/activate" 2>/dev/null
    echo 0 > "$SYS/activate_mode" 2>/dev/null
    echo 0 > "$SYS/effect_id" 2>/dev/null
    echo 200 > "$SYS/duration" 2>/dev/null
    n=$((n + 1))
done

wait $hal_pid