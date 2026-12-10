my $s = $ENV{CHALK_NO_SUCH} // 'Az'; my $r = \$s; my $o = $s++; my $p = ++$s; print "$o $p $$r\n";
