# what comes from outside is a string
# runs: 41 | forty
use v5.44;
my $given = $ARGV[0] // '';
#: $given  Str
open my $in, '<', \"41\n";
my $line = <$in>;
#~ $line  Str | Undef
my $path = $ENV{PATH};
#~ $path  Str | Undef
