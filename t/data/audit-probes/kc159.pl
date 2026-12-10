my $s = $ENV{CHALK_NO_SUCH} // 'ab'; my $r = \$s; (my $x = $$r) .= 'z'; print "$x $s\n";
