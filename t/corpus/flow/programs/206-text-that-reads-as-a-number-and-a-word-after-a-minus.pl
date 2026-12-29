# text that reads as a number, and a word after a minus
use v5.44;
my $text = '1.50';
my $twice = $text * 2;
#~ $twice  Num | Inf | NaN
my %option = (-text => 'x');
#~ $option{-text}  Str | Undef
