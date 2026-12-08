my $v = $ENV{CHALK_NO_SUCH}; my $r = defined $v ? $v : do { my $t = 'x'; $t x 2 }; print "$r\n";
