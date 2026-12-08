my $y = $ENV{CHALK_NO_SUCH} // 'abc'; my $c = ($y =~ tr/a//); my $x; ($x = $y) .= 'z'; (my $t = $y)++; print "$x $t $y\n";
