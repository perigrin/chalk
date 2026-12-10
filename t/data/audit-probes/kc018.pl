my $s = $ENV{CHALK_NO_SUCH} // 'hello'; my $r = \$s; substr(my $t = $s, 0, 1) .= 'X'; print "$s $t\n";
