print join(",", map { sprintf "%02x", $_ } unpack("C*", pack("q", 1))), "\n";
