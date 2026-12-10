sub lst { my @r = (4, 5, 6); return @r } sub one { my @r = (4, 5, 6); return @r[0, 1] } my $a = lst(); my $b = one(); print "$a $b\n";
