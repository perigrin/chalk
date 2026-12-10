our $Y = $ENV{CHALK_NO_SUCH} // 'ab'; (my $x = $Y) .= 'z'; print "$x $Y\n";
