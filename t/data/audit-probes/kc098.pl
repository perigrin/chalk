my $id = $ENV{CHALK_NO_SUCH} // 'x8'; my @ids = map { $id++ } 1 .. 3; print "@ids $id\n";
