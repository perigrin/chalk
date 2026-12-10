my $s = $ENV{CHALK_NO_SUCH} // 'ab'; my $r = \$s; my $x; ($x = $$r) =~ s/a/A/; chop(my $y = $$r); print "$x $y $s\n";
