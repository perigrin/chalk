# ABOUTME: Guard (CLAUDE.md code style): every module and test (.pm, .t) starts with two
# ABOUTME: `# ABOUTME:` lines, and every lib/ module says `use 5.42.0` and `use utf8`.
use 5.42.0;
use lib 't/lib';
use Test::Chalk;
use File::Find;

my @files;
find( sub { push @files, $File::Find::name if /\.(?:pm|t)\z/ }, 'lib', 't' );

for my $file ( sort @files ) {
    open my $fh, '<:utf8', $file or die "$file: $!";
    my @head = grep { !/^#!/ } map { scalar <$fh> // '' } 1 .. 3;
    my @lines = ( @head, <$fh> );
    my @bad;
    push @bad, 'its first two lines are not `# ABOUTME:` comments'
        unless ( grep { /^# ABOUTME:/ } @head[ 0, 1 ] ) == 2;
    if ( $file =~ m{\Alib/} ) {
        push @bad, 'no `use 5.42.0`' unless grep { /^use (?:5\.42\.0|v5\.42(?:\.0)?);/ } @lines;
        push @bad, 'no `use utf8`'   unless grep { /^use utf8;/ } @lines;
    }
    ok( !@bad, "$file: header" ) or diag join "\n", @bad;
}

done_testing;
