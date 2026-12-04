my $x = 1; my $o = {k => \$x}; my $s = join ",", ${$o->{k}}, do { $x = 9; "d" }; print "$s\n";
