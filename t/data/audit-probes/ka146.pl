use Scalar::Util 'refaddr'; my $a = []; my $b = $a; my $c = []; print refaddr($a) == refaddr($b) ? 1 : 0, refaddr($a) == refaddr($c) ? 1 : 0, "\n";
