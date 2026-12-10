my $s = $ENV{CHALK_NO_SUCH} // 'abc'; my $r = \$s; our $X; my $q = \($X = $s); $$q .= 'z'; print "$s $X\n";
