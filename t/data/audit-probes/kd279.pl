my $s = $ENV{CHALK_NO_SUCH} // 'ab'; my $r = \$s; my @a = ($s, $$r); $a[0] .= 'z'; $a[1] .= 'y'; print "@a $s\n";
