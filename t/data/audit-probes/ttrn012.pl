my ($n, $s) = unpack("N/a*", pack("N/a*", "hello")); print defined $s ? "$n$s" : $n, "\n";
