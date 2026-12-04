my $x = 1; my %r = (k => \$x); my $s = join ",", ${$r{k}}, do { $x = 9; "d" }; print "$s\n";
