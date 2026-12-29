# a list in scalar context keeps its last value
use v5.44;
sub pair { return ([], 5) }
#! pair()  List[Scalar]
my $first = pair();
#: $first  Int
