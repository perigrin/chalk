our %H = (a => 1); eval { local $H{a} = 2; die "x\n" }; print "$H{a}\n";
