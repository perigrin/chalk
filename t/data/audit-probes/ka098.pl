sub pair { my $v = 0; return (sub { $v++ }, sub { $v }) } my ($inc, $get) = pair(); $inc->() for 1 .. 4; print $get->(), "\n";
