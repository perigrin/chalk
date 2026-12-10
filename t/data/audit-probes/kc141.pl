sub f { join ',', @_ } my $x = $ENV{CHALK_NO_SUCH} // 1; print f($x, $x += 10), "\n";
