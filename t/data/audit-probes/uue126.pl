my @a = (1,2,3); for (@a) { $_ *= 2 } for my $e (@a) { $e += 1 } my @b = @a; for (@b) { $_ = 0 } for my $i (0..$#a) { $a[$i] .= "!" } for (my $i = 0; $i < @a; $i++) { $a[$i] .= $i } print "@a|@b\n";
