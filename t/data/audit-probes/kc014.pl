my $s = $ENV{CHALK_NO_SUCH} // 'abc'; my $r = \$s; my $t; my $q = \($t = $s); $$q .= 'z'; print "$s $t\n";
