my @a = (3,1,2); my ($min) = sort { $a <=> $b } @a; print "$min\n"; my $c = () = sort @a; print "$c\n";
