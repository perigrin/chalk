our $d = 0; sub lv { local $d = $d + 1; die "deep\n" if $d > 2; lv() } eval { lv() }; print "$d$@";
