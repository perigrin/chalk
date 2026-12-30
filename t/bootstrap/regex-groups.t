# ABOUTME: Chalk::Regex::Groups: how many groups a pattern has, and which of them take part in every match of it,
# ABOUTME: held against perl's own matches.
use 5.42.0;
use utf8;
use Test::More;
use Chalk::Regex::Groups;

my sub groups ( $pattern, $flags = '' ) {
    my $of = Chalk::Regex::Groups::of_pattern( $pattern, $flags );
    return $of ? join( '', map { $_ ? 'S' : 'u' } $of->@* ) : 'not known';
}
# [ pattern, flags, S for a group that takes part in every match and u for one that may not, texts that it matches ]
no warnings qw(regexp syntax);    # (`\c(` could be written `h`)
my @case = (
    [ 'a',                     '',   '' ],
    [ '(a)',                   '',   'S' ],
    [ '(a)|b',                 '',   'u',   'a', 'b' ],
    [ '(a|b)',                 '',   'S',   'a', 'b' ],
    [ '((a)|b)',               '',   'Su',  'a', 'b' ],
    [ '(a)?(b)',               '',   'uS',  'ab', 'b' ],
    [ '(a)*b',                 '',   'u',   'b', 'aab' ],
    [ '(a)+b',                 '',   'S',   'aab' ],
    [ '(a){0}b',               '',   'u',   'b' ],
    [ '(a){0,2}b',             '',   'u',   'b' ],
    [ '(a){,2}b',              '',   'u',   'b' ],
    [ '(a){ 0, 2 }b',          '',   'u',   'b' ],
    [ '(a){1,2}b',             '',   'S',   'ab' ],
    [ '(a){10}',               '',   'S',   'aaaaaaaaaa' ],
    [ '(?:(a)(b)?)+',          '',   'Su',  'a', 'ab' ],
    [ '(?:(a)|b)c',            '',   'u',   'ac', 'bc' ],
    [ '(?:(a))?c',             '',   'u',   'c' ],
    [ '(?>(a))c',              '',   'S',   'ac' ],
    [ '(?i:(a))c',             '',   'S',   'Ac' ],
    [ '(?=(a))a',              '',   'u',   'a' ],
    [ '(?!(a))b',              '',   'u',   'b' ],
    [ '(?<=(a))b',             '',   'u',   'ab' ],
    [ '(?<!(a))b',             '',   'u',   'b' ],
    [ '(?<n>a)(?\'m\'b)(?P<o>c)', '', 'SSS', 'abc' ],
    [ '[(](a)[)]',             '',   'S',   '(a)' ],
    [ '[]()](a)',              '',   'S',   ']a' ],
    [ '[^](](a)',              '',   'S',   'xa' ],
    [ '[[:alpha:](](a)',       '',   'S',   'xa' ],
    [ '[\\](](a)',             '',   'S',   ']a' ],
    [ '\\((a)\\)\\|',          '',   'S',   '(a)|' ],
    [ '\\\\(a)',               '',   'S',   '\\a' ],
    [ '\\c((a)',               '',   'S',   "ha" ],
    [ '(a)(?#(b|?)?',          '',   'u',   'a', '' ],
    [ '(a) ?b',                '',   'S',   'ab', 'a b' ],
    [ '(a) ?b',                'x',  'u',   'ab', 'b' ],
    [ "(a) # (b)|\n ?b",       'x',  'u',   'ab', 'b' ],
    [ '(a)[#](b)',             'x',  'SS',  'a#b' ],
    [ '(a)#(b)',               '',   'SS',  'a#b' ],
    [ '(a)??b',                '',   'u',   'b' ],
);
for my $case (@case) {
    my ( $pattern, $flags, $want, @text ) = $case->@*;
    is groups( $pattern, $flags ), $want, "/$pattern/$flags" =~ s/\n/\\n/r;
    my $has = "" =~ ( $flags ? qr/(?x:$pattern
)|/ : qr/$pattern|/ ) ? $#+ : -1;
    is $has, length $want, '... and perl counts as many';
    for my $text (@text) {
        my @got = $text =~ ( $flags ? qr/$pattern/x : qr/$pattern/ );
        ok @got, "... '$text' matches";
        is_deeply [ grep { substr( $want, $_, 1 ) eq 'S' && !defined $got[$_] } 0 .. length($want) - 1 ], [], '... and gives the sure ones';
    }
}
is groups( $_->@* ), 'not known', "not known: /$_->[0]/" . ( $_->[1] // '' )
    for [''], [ '(a)', 'n' ], ['(?|(a)|(b))'], ['(a)(?1)'], ['(a)(?R)'], ['(?&n)'], ['(?(1)a|b)'], ['a(*ACCEPT)(b)'], ['(?{1})(a)'], ['(??{1})(a)'],
    ['(?x)(a) ?'], ['(?^x:(a) ?)'], ['(?n:(a))'], ['(a'], ['a)'], ['(?[ [a] ])(a)'], ['(a)[b'];
done_testing;
