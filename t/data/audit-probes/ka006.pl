use Scalar::Util 'refaddr'; my $v = [1]; my @n = ([$v], [undef], [[2]]); my $c = grep { refaddr($_->[0] // 0) == refaddr($v) } @n; print "$c\n";
