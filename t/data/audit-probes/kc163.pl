my $s = $ENV{CHALK_NO_SUCH} // 'abc'; my $r = \$s; my $q = \(my $t = $s); $$q .= 'z'; print "$s $t\n";
