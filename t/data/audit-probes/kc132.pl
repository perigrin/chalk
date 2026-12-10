my @a = (1, 2, 3); my $d = delete $a[2]; my $e = delete $a[0]; print scalar(@a), " $d $e ", defined $a[0] ? 'd' : 'u', "\n";
