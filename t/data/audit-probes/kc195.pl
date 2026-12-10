my %h = (k => 1); my $s = $ENV{CHALK_NO_SUCH} // 3; my $r = \$s; my $t; my $q = \($t = $s); $$q += $h{k}; print "$s $t\n";
