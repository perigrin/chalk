pipe(my $r, my $w) or die; my $rin = ''; vec($rin, fileno($r), 1) = 1; select($rin, undef, undef, 0); print unpack('b*', $rin) =~ tr/1//, "\n";
