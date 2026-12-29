# while tests what readline gives for undef
use v5.44;
open my $in, '<', \"0" or die;
while ( my $line = readline $in ) {
    #: $line  Str
}
