# a sub that is assigned while the program runs is not there before
use v5.44;
no strict 'refs';
no warnings 'once';
sub AUTOLOAD { [] }
my $before = f();
*f = sub { 1 };
#~ $before  Int | ArrayRef
