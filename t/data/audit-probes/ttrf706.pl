my $x = [1, 2]; for ($x->[0]) { undef $x->[0]; print $_ // "u", "\n" }
