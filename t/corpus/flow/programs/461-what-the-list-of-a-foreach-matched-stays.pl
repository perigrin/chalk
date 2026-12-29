# what the list of a foreach matched stays
use v5.44;
for my $part ( 'n=5' =~ /n=(\d)/ ) { }
#~ $1  Str | Undef
