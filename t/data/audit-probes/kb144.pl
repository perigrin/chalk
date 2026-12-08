my $x = $ENV{CHALK_NO_SUCH}; my @r = map { $_ // 'u' } ($x, 1); print "@r\n";
