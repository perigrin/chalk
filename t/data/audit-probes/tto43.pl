sub c1 { my $x = shift; $x and return "t"; $_[0] =~ /(\d)(\d)/ } my @a = c1(0, "ab"); my @b = c1(0, "12"); print scalar(@a), scalar(@b), "\n";
