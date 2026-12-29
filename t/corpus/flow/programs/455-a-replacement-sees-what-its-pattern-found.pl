# a replacement sees what its pattern found
use v5.44;
my $text = 'aa';
my $new;
$text =~ s/(a)/$new = $1/e;
#~ $new  Str | Undef
$text =~ s/(a)(b)?/x/ or die;
#: $1  Str
