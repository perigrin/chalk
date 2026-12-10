my $s = $ENV{CHALK_NO_SUCH} // 'ab'; my $rs = \$s; my $x; my $f = sub { $x }; ($x = $s) .= 'z'; print $f->(), " $s\n";
