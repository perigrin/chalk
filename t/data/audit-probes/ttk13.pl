sub mk { my $c = 0; (sub { ++$c }, sub { --$c }, sub { $c }) } my ($inc, $dec, $get) = mk(); $inc->() for 1..5; $dec->(); my ($i2, undef, $g2) = mk(); $i2->(); print $get->(), $g2->(), "\n";
