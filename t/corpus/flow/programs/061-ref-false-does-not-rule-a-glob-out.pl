# ref false does not rule a glob out
# runs: | 1 | 2 | 5
use v5.44;
my $x = ([], 1, *STDOUT)[$ARGV[0] // 0];
if (!ref $x) {
    #: $x  Undef | Int | Glob
}
