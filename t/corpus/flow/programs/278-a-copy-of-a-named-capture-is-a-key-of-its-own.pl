# a copy of a named capture is a key of its own
use v5.44;
my %h;
'id=1' =~ /(?<n>\w+)=/;
my $k = $+{n};
'to=2' =~ /(?<n>\w+)=/;
my $j = $+{n};
$h{$k} = 5;
$h{$j} = [];
#~ $h{$k}  Int | ArrayRef
