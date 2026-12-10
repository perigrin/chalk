my $s = $ENV{CHALK_NO_SUCH} // 'ab'; my $r = \$s; my $x = ($s .= 'z'); $x .= 'y'; print "$x $s $$r\n";
