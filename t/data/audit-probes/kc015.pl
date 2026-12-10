my $s = $ENV{CHALK_NO_SUCH} // 'abc'; my $r = \$s; ${\ (my $t = $s)} .= 'z'; print "$s\n";
