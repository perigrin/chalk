# localtime after => gives nine values
use v5.44;
#! localtime(0)  List[Scalar]
my %h = (now => localtime(0), zone => 'UTC');
