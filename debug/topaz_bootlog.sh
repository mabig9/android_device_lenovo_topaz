#!/system/bin/sh
# TB710FU bring-up only (debug/, TOPAZ_DEBUG=true): boot logs from early boot to
# /metadata/topaz_bootlog/boot<N>, the last two boots. /metadata is 64 MB and also
# holds the FBE keys and the OTA snapshot state, so each boot is capped at ~6 MB.
D=/metadata/topaz_bootlog
mkdir -p $D
n=$(cat $D/boot_count 2>/dev/null || echo 0); n=$((n + 1)); echo $n > $D/boot_count
B=$D/boot$((n % 2)); rm -rf $B; mkdir -p $B
echo "boot $n uptime $(cut -d' ' -f1 /proc/uptime)" > $B/info.txt
getprop > $B/props_start.txt
logcat -b all -v threadtime -f $B/logcat.txt -r 1024 -n 3 &
dmesg -w 2>&1 | head -c 1500000 > $B/dmesg.txt &
snap() {
  { echo "== uptime $(cut -d' ' -f1 /proc/uptime)"
    getprop | grep -E 'sys.boot_completed|init.svc|sys.usb|ro.crypto|vold|apexd|sys.powerctl|selinux'
    echo "== mounts"; grep -E ' /data | /metadata | /vendor | /system ' /proc/mounts
  } > $B/snap_$1.txt 2>&1
  sync
}
t=0
while [ $t -lt 600 ]; do
  sleep 15; t=$((t + 15))
  snap $(printf %03d $t)
  # Keep ADB reachable: if USB is left at none, go back to mtp,adb.
  [ "$(getprop sys.usb.config)" = none ] && { setprop sys.usb.config mtp,adb; echo "$t usb none -> mtp,adb" >> $B/info.txt; }
  [ "$(getprop sys.boot_completed)" = 1 ] && [ ! -e $B/props_boot.txt ] && { getprop > $B/props_boot.txt; echo "boot_completed by $t s" >> $B/info.txt; }
done
getprop > $B/props_end.txt; sync
wait
