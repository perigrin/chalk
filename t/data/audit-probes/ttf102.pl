my $s = "ab"; $s =~ /a/g; { local $_ = $s; print defined pos ? "d" : "u" } print pos($s), "\n";
