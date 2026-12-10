our $Y = $ENV{CHALK_NO_SUCH} // 'ab'; my $t; my $q = \($t = $Y); $$q .= 'z'; print "$Y $t\n";
