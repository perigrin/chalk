my $x; my $f = sub { $x }; chop($x = $ENV{CHALK_NO_SUCH} // 'ab'); print $f->(), "\n";
