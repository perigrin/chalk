sub f { $_[0] .= 'z' } our $Y = $ENV{CHALK_NO_SUCH} // 'ab'; f(my $x = $Y); print "$x $Y\n";
