# two copies of what a match wrote are two keys
use v5.44;
my %rule;
'max 5' =~ /^(\w+)/;
my $name = $1;
'names a' =~ /^(\w+)/;
my $other = $1;
$rule{$name} = 5;
$rule{$other} = ['a'];
#~ $rule{$name}  Int | ArrayRef
