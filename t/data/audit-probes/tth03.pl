my $s = "foobar foobaz"; my @m = $s =~ /foo(?=baz)/g; my @n = $s =~ /foo(?!bar)(\w+)/g; my @l = $s =~ /(?<=foo)(ba.)/g; my @k = $s =~ /(?<!o)(ba.)/g; print scalar(@m), "@n|@l|", scalar(@k), "\n";
