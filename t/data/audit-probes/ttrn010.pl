print pack("c", -1) eq "\xff" ? "y" : "n", unpack("c", "\xff"), "\n";
