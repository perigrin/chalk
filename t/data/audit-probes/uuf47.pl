use feature 'try'; no warnings; my @r = map { my $v = $_; my $o; try { die "x\n" if $v == 2; $o = "o$v" } catch ($e) { $o = "c$v" } $o } 1..3; print "@r\n";
