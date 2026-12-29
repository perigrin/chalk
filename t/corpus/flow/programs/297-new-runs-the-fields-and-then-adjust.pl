# new runs the fields and then ADJUST
use v5.44;
use experimental 'class';
my $saw = 1;
class Point {
    ADJUST { $saw = 'abc' }
    field $x = do { $saw = []; 1 };
}
my $p = Point->new;
#~ $saw  Str | ArrayRef
