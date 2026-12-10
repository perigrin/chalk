my $s = $ENV{CHALK_NO_SUCH} // 'a'; my $r = \$s; my $t = $s; $t++; $$r++; print "$s $t\n";
