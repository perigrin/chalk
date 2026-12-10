my $s = $ENV{CHALK_NO_SUCH} // 'ab'; my $r = \$s; my $x = ($$r .= 'z'); $x .= 'y'; print "$x $s\n";
