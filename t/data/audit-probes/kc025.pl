my $v = $ENV{CHALK_NO_SUCH} // 4; my $r = \$v; (my $x = $$r)++; (my $w = $$r) -= 1; print "$x $w $v\n";
