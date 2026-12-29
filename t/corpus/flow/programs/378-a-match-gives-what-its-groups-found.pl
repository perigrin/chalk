# a match gives what its groups found
# runs: | 1
use v5.44;
my $line = @ARGV ? 'size=10' : '?';
my ( $name, $size ) = $line =~ /(\w+)=(\d+)/;
#: $name  Str | Undef
#: $size  Str | Undef
my @letter = $line =~ /[a-z]/g;
for my $one (@letter) {
    #: $one  Str
}
my ($is) = $line =~ /size/;
#: $is  Int | Undef
my $matches = $line =~ /(size)/;
#: $matches  True | False
