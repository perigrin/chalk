my @a = ('p', 'q'); my $r = \@a; my $i = $ENV{CHALK_NO_SUCH} // 1; (my $x = $a[$i]) .= 'z'; print "$x @a\n";
