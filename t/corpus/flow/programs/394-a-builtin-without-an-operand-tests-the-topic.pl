# a builtin without an operand tests the topic
use v5.44;
my $got = 0;
for ( undef, [] ) { next if !defined; $got = $_ }
#~ $got  ArrayRef | Int
