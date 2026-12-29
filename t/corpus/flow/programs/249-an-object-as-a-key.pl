# an object as a key
use v5.44;
package Day { use overload '""' => sub { "day $_[0]{n}" } }
my $day = bless { n => 1 }, 'Day';
my %h;
$h{$day} = 5;
$day->{n} = 2;
#~ $h{$day}  Int | Undef
