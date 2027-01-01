# ABOUTME: Chalk::IR::Analysis::Flow on arrays by position: what shift, push and a write by an index make of the
# ABOUTME: list an array has, and where that list is not known and each element may be any of them.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::FlowCase qw(wire_of graphs probed);
use Chalk::IR::Analysis::Flow;
use Chalk::IR::Analysis::Flow::List;
use Chalk::IR::Analysis::Flow::Type;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# --- the lists themselves
my sub type ($name) { return Chalk::IR::Analysis::Flow::Type->named($name) }
# list('Int', 'Str?', 'Ref...'): positions that are there, that may be absent, and a rest.
my sub list (@of) {
    my @there = map { type( $_ =~ s/[?.]+\z//r ) } grep { !/\.\.\.\z/ } @of;
    my ($rest) = map { type( $_ =~ s/\.\.\.\z//r ) } grep { /\.\.\.\z/ } @of;
    return Chalk::IR::Analysis::Flow::List->of( scalar( grep { !/[?.]\z/ } @of ), \@there, $rest // type('None') );
}
my sub is_list ( $got, $want, $name ) { return is( $got->text, $want, $name ) }
is_list( list( 'Int', 'Str?' ), 'List[Int, Str?]', 'a list as it is written' );
is( list( 'Int', 'Str?' ), list( 'Int', 'Str?' ), 'two that are the same are one object' );
is_list( list( 'Int', 'Undef' )->join( list('Str') ),            'List[Str, Undef?]',              'joined by position' );
is_list( list( 'Int', 'Undef' )->join( list('Str...') ),         'List[Str?, Str|Undef?, Str...]', 'with one that has a rest' );
is_list( list( 'Int', 'Undef?' )->then( list('ArrayRef') ),      'List[Int, ArrayRef|Undef, ArrayRef?]', 'one after another' );
is_list( list( 'ArrayRef?', 'HashRef...' )->then( list('Str') ), 'List[ArrayRef|Str, HashRef|Str...]', 'after a rest' );
is_list( list( 'Int', 'Str?' )->without_first,                   'List[Str?]',                     'without its first' );
is_list( list( 'Int', 'Str?' )->without_last,                    'List[Int?]',                     'without its last' );
is_list( list( 'Int', 'Str' )->without_last,                     'List[Int]',                      '... that is there' );
my $no_list = Chalk::IR::Analysis::Flow::List->none;
is( list('Int')->then($no_list),            $no_list, 'one that there is no answer for yet leaves none' );
is( $no_list->then( list('Int') ),          $no_list, '... before it too' );
is( list( 'Int', 'Str?' )->last->text,       'Str',       'its last' );
is( list( 'Int', 'Undef?' )->last->text,     'Int|Undef', '... of two' );
is( list('Int?')->first->text,               'Int|Undef', 'its first, that may be absent' );
is_list( list('Int')->with( 2, type('Str') ),      'List[Int, Undef, Str]',        'written past its end' );
is_list( list('Int?')->with( 0, type('Str') ),     'List[Str]',                    'written where it may end' );
is_list( list('Int')->reaching(1),                 'List[Int, Undef]',             'an element made' );
is_list( list( ('Int') x 9 ),                      'List[Int, Int, Int, Int, Int, Int, Int, Int, Int...]', 'eight positions' );
is( list( 'Int', 'Str?' )->join( Chalk::IR::Analysis::Flow::List->any )->is_known, false, 'one that is not known' );

# gives(TYPE, NAME, SOURCE): the one probe of the program is given a value of that type.
my sub gives ( $type, $name, $source ) {
    my $graphs = graphs( wire_of("use v5.42; no warnings; use feature 'class';\n$source\n") );
    my $flow   = Chalk::IR::Analysis::Flow->run($graphs);
    my $at     = probed( $graphs, $flow )->{0} // die "$name: no probe\n";
    is( $flow->joined( map { $_->@* } @$at )->text, $type, $name );
}
# has_all(TYPE, NAME, SOURCE): ... of that type, or of a wider one.
my sub has_all ( $type, $name, $source ) {
    my $graphs = graphs( wire_of("use v5.42; no warnings; use feature 'class';\n$source\n") );
    my $flow   = Chalk::IR::Analysis::Flow->run($graphs);
    my $is     = $flow->joined( map { $_->@* } probed( $graphs, $flow )->{0}->@* );
    ok( $is->holds( Chalk::IR::Analysis::Flow::Type->named( split /\|/, $type ) ), $name ) or diag( $is->text );
}
my $see = 'main::PROBE(0, $x);';

# --- what each operation leaves
gives( 'ArrayRef', 'an element of a list',           "my \@a = (1, []); my \$x = \$a[1];\n$see" );
gives( 'Undef',    'past its end',                   "my \@a = (1, []); my \$x = \$a[2];\n$see" );
gives( 'ArrayRef', 'after a shift',                  "my \@a = (1, []); shift \@a; my \$x = \$a[0];\n$see" );
gives( 'Int',      'what shift gives',               "my \@a = (1, []); my \$x = shift \@a;\n$see" );
gives( 'ArrayRef', 'what pop gives',                 "my \@a = (1, []); my \$x = pop \@a;\n$see" );
gives( 'ArrayRef', 'pushed',                         "my \@a; push \@a, 1; push \@a, []; my \$x = \$a[1];\n$see" );
gives( 'Int',      'put before',                     "my \@a = ([]); unshift \@a, 1, 2; my \$x = \$a[1];\n$see" );
gives( 'Undef',    'a hole',                         "my \@a = (1); \$a[2] = 3; my \$x = \$a[1];\n$see" );
gives( 'Int',      'by a reference',                 "my \$r = [[], 1]; shift \@\$r; my \$x = \$r->[0];\n$see" );
gives( 'ArrayRef', 'by another name of it',          "my \$r = [1, 2]; my \$q = \$r; \@\$q = (1, []); my \$x = \$r->[1];\n$see" );
gives( 'ArrayRef', 'an array in a list',             "my \@a = (1, 2); my (\$p, \$q, \$x) = (\@a, []);\n$see" );
gives( 'Int',      'a copy',                         "my \@a = ([], 1); my \@b = \@a; my \$x = \$b[1];\n$see" );
gives( 'ArrayRef|Undef', 'one that may be there',    "my \@a = (1); push \@a, [] if rand > 1; my \$x = \$a[1];\n$see" );
gives( 'Int',      'each turn has its own',          "my \$x; for my \$i (1, 2) { my \@a; push \@a, \$i; \$x = \$a[0];\n$see\n}" );
gives( 'Int',      'made in a loop, and shifted',    "for my \$i (1, 2) { my \$r = [[], 1]; shift \@\$r; my \$x = \$r->[0];\n$see\n}" );

gives( 'Undef',    'the list that a call gives',     "sub f { return (1, undef) } my \@a = f(); my \$x = \$a[1];\n$see" );
gives( 'Int',      '... with one before it',         "sub f { return (1, undef) } my \@a = f(); unshift \@a, 'abc'; my \$x = \$a[1];\n$see" );
gives( 'Int|Undef', '... or a shorter one',          "sub f { return if rand > 1; return (1, []) } my \@a = f(); my \$x = \$a[0];\n$see" );
gives( 'ArrayRef', 'what a sub is given',            "sub f { my \@a = \@_; my \$x = \$a[1];\n$see\n} f(1, []);" );
gives( 'ArrayRef', '... after a shift',              "sub f { my \$n = shift; my \@a = \@_; my \$x = \$a[0];\n$see\n} f(1, []);" );
gives( 'ArrayRef|Undef', '... by some calls',        "sub f { my \@a = \@_; my \$x = \$a[1];\n$see\n} f(1, []); f(2);" );

# --- where the list is not known any more
my $any = 'ArrayRef|Int|Undef';
gives( $any, 'a shift by a sub',                     "my \@a = (1, []); sub f { shift \@a } f(); my \$x = \$a[0];\n$see" );
gives( $any, 'by a sub that is given it',            "sub f (\$r) { shift \@\$r } my \$r = [1, []]; f(\$r); my \$x = \$r->[0];\n$see" );
gives( $any, 'by another name',                      "my \$r = [1, []]; my %h = (k => \$r); shift \$h{k}->\@*; my \$x = \$r->[0];\n$see" );
gives( $any, 'splice',                               "my \@a = (1, []); splice \@a, 0, 1; my \$x = \$a[0];\n$see" );
gives( $any, 'at an index that is not known',        "my \@a = (1, 1); \$a[rand 2] = []; my \$x = \$a[0]; \$x = undef if rand > 1;\n$see" );
gives( $any, 'in a loop',                            "my \@a = (1, []); for (1, 2) { my \$x = \$a[0];\n$see\nshift \@a }" );
gives( $any, 'an array that a sub fills before',     "f(); my \@a; sub f { push \@a, 1, [] } f(); my \$x = \$a[0];\n$see" );
gives( $any, 'a state array',                        "sub f { state \@a; push \@a, 1; push \@a, []; my \$x = shift \@a;\n$see\n} f(); f();" );
gives( 'ArrayRef|Int', 'written through its elements', "my \@a = (1, 2); for my \$e (\@a) { \$e = [] if rand > 1 } my \$x = \$a[0];\n$see" );

# --- an element that is made and has no value
gives( 'Undef', 'by a reference to it',              "my \@a = (1); my \$to = \\\$a[2]; my (\$p, \$q, \$x) = (\@a, []);\n$see" );
gives( 'Undef', 'by a foreach over it',              "my \@a = (1); for (\$a[1]) { } my (\$p, \$x) = (\@a, []);\n$see" );
gives( 'ArrayRef|Undef', 'by a sub that is given it', "sub f { my \$r = \\\$_[0]; 1 } my \@a = (1); f(\$a[1]); my (\$p, \$x) = (\@a, []);\n$see" );

# --- in whatever order the work is done
# (which array a call changes, may not be known when it is first looked at)
for my $case (
    [ 'ArrayRef', 'sub f { return [] } my @a = (1, []); my $r = f(); push @$r, 1; shift @a; f()->[0] = 1; my $x = $a[0];' ],
    [ 'Int|Undef', 'sub f ($r) { push @$r, 1; my $x = $r->[0]; main::PROBE(0, $x); } my @a; push @a, 1; f([2]);' ],
    [ 'Int',      'my @a = ([], 1); my %h = (k => [1]); for my $r (values %h) { push @$r, []; $r->[0] = 1 } shift @a; my $x = $a[0];' ],
) {
    my ( $type, $source ) = $case->@*;
    my $graphs = graphs( wire_of( "use v5.42; no warnings;\n$source\n" . ( $source =~ /PROBE/ ? '' : $see ) . "\n" ) );
    my %got;
    for my $seed ( 1 .. 40 ) {
        my $s = $seed;
        my $is;
        try {
            my $flow = Chalk::IR::Analysis::Flow->run( $graphs, pick => sub ($n) { $s = ( $s * 1103515245 + 12345 ) % 2147483648; int( $s / 65536 ) % $n } );
            $is = $flow->joined( map { $_->@* } probed( $graphs, $flow )->{0}->@* )->text;
        }
        catch ($e) { $is = $e }
        $got{$is} = true;
    }
    is( join( ', ', sort keys %got ), $type, "one answer: $source" );
}

# --- the list that an operator gives
gives( 'Int',             'the first of a sorted list',           "my \@l = (3, 1); my (\$x) = sort { \$a <=> \$b } \@l;\n$see" );
gives( 'ArrayRef|Int',    '... which may be any of it',           "my \@l = (3, []); my (\$x) = reverse \@l;\n$see" );
gives( 'Int|Undef',       '... and none is after the last',       "my \@l = (3, 1); my (\$p, \$q, \$x) = (sort \@l, \@ARGV ? 1 : ());\n$see" );
gives( 'ArrayRef',        'an element of a slice',                "my \@a = (1, [], 'abc'); my (\$x, \$y) = \@a[1, 0];\n$see" );
gives( 'Int',             'the other',                            "my \@a = (1, [], 'abc'); my (\$y, \$x) = \@a[1, 0];\n$see" );
gives( 'Undef',           'a slice past the end has undef',       "my \@a = (1, []); my (\$x, \$y) = \@a[2, 0];\n$see" );
gives( 'ArrayRef',        'what comes after a slice',             "my \@a = (1, 2); my (\$p, \$q, \$x) = (\@a[1, 7], []);\n$see" );
gives( 'ArrayRef|Str|Undef', 'any, in a slice of what was shifted since', "my \@a = (1, [], 'abc'); my (\$x) = (\@a[0], scalar(shift \@a));\n$see" );
gives( 'ArrayRef',        'an empty list picked from has none',   "my \@e = ()[0]; my (\$x) = (\@e, []);\n$see" );
gives( 'ArrayRef',        'an array repeated',                    "my \@a = (1, []); my (\$p, \$q, \$r, \$x) = (\@a) x 2;\n$see" );

# --- how many there are says which way a test goes
gives( 'ArrayRef',        'an array that has an item is true',    "sub f { return undef } my \$x = 1; if (my \@a = f()) { \$x = [] }\n$see" );
gives( 'Int',             'one that has none is false',           "my \@a; my \$x = 1; if (\@a) { \$x = [] }\n$see" );
gives( 'ArrayRef|Int',    'one that may have some is either',     "my \@a = \@ARGV; my \$x = 1; if (\@a) { \$x = [] }\n$see" );
gives( 'ArrayRef|Int',    'and one that a loop empties',          "my \@a = (1); my \$x = 1; for my \$n (1, 2) { if (\@a) { \$x = 2 } else { \$x = [] } shift \@a }\n$see" );

# --- a hash made of a list that has its positions
gives( 'HashRef|Undef',   'of what a call gives',                 "sub f { return (a => {}) } my \%h = f(); my \$x = \$h{a};\n$see" );
gives( 'HashRef|Undef',   '... beside another pair',             "sub f { return (a => {}) } my \%h = (b => 1, f()); my \$x = \$h{c};\n$see" );
gives( 'ArrayRef|Undef',  '... and after half of one',            "sub f { return ([], 'k') } my \%h = ('b', f(), []); my \$x = \$h{c};\n$see" );
gives( 'HashRef|Str|Undef', 'of a list that may be of any length', "sub f { return (a => {}) if \@ARGV; return 'a' } my \%h = (f(), 'b', 'c'); my \$x = \$h{a};\n$see" );
gives( 'HashRef|Undef',   'a hash that is a field',               "use experimental 'class'; class Box { field \%named = (a => {}); method named { return \$named{a} } } my \$x = Box->new->named;\n$see" );

gives( 'ArrayRef|Str',    'a field given by a choice of lists, or its default', "use experimental 'class'; class User { field \$name :param = []; method name { return \$name } } my \$x = User->new(\@ARGV ? (name => 'ann') : ())->name;\n$see" );

# --- the items of a list that a loop takes where it stands
gives( 'ArrayRef',        'a closure over a foreach variable',     "my \@c; for my \$y ([]) { push \@c, sub { return \$y } } my \$x = \$c[0]->();\n$see" );
gives( 'ArrayRef',        'an item that map walks',                "my \@a = ([]); my \@b = map { my \$y = \$_; sub { \$y } } \@a; my \$x = \$b[0]->();\n$see" );
gives( 'HashRef|Int|Undef', '... and that is written through it',    "my \@a = (1); my \@c; for my \$y (\@a, 2) { \$y = {}; push \@c, sub { \$y } } my \$x = \$a[0];\n$see" );

# --- an array that is another one on another path
gives( 'Str',             'the first item of either',              "my \@a = (1, []); if (\@ARGV) { \@a = ('abc') } my \$x = \$a[0];\n$see" );
gives( 'ArrayRef|Undef',  'the second',                            "my \@a = (1, []); if (\@ARGV) { \@a = ('abc') } my \$x = \$a[1];\n$see" );
gives( 'ArrayRef|HashRef', 'one pushed to either',                 "my \@a = (1, []); if (\@ARGV) { \@a = ('abc') } push \@a, {}; my \$x = \$a[1];\n$see" );
gives( 'ArrayRef|Str',    'all of either, in a list',             "my \@a = (1, []); if (\@ARGV) { \@a = ('abc') } my \$x; for my \$y (\@a) { \$x = \$y;\n$see\n}" );

# --- an array or a hash that is filled anew: its elements are what it was filled with, whatever they were
gives( 'Int', 'a refill of an array that has a reference to it', "my \@a = (1); my \$r = \\\@a; \$a[0] = []; \@a = (1);\nmain::PROBE(0, \$a[0]);" );
gives( 'Int', '... of one that has none', "my \@a = (1); \$a[0] = []; \@a = (1);\nmain::PROBE(0, \$a[0]);" );
gives( 'Undef', '... with nothing', "my \@a = (1); my \$r = \\\@a; \$a[0] = []; \@a = ();\nmain::PROBE(0, \$a[0]);" );
gives( 'Undef', '... by undef', "my \@a = (1); my \$r = \\\@a; \$a[0] = []; undef \@a;\nmain::PROBE(0, \$a[0]);" );
has_all( 'ArrayRef', '... of a field', "use experimental 'class'; class K { field \@a = (1); field \%h = (k => 1); method m {\n\@a = ([]);\nmain::PROBE(0, \$a[0]);\n} }\nK->new->m;" );
# (what is read by a key may be absent, and an analysis need not know that it is not)
has_all( 'Int', 'a refill of a hash that has a reference to it', "my \%h = (k => 1); my \$r = \\\%h; \$h{k} = []; \%h = (k => 1);\nmain::PROBE(0, \$h{k});" );
has_all( 'ArrayRef', '... of a field', "use experimental 'class'; class K { field \@a = (1); field \%h = (k => 1); method m {\n\%h = (k => []);\nmain::PROBE(0, \$h{k});\n} }\nK->new->m;" );
has_all( 'Undef', '... by undef', "my \%h = (k => 1); my \$r = \\\%h; \$h{k} = []; undef \%h;\nmain::PROBE(0, \$h{k});" );
has_all( 'ArrayRef', 'a slice of an array that is assigned to', "my \@a = (1, 2); \@a[0, 1] = ([], []);\nmain::PROBE(0, \$a[0]);" );
has_all( 'ArrayRef', '... behind a reference', "my \$r = [1, 2]; \@\$r[0, 1] = ([], []);\nmain::PROBE(0, \$r->[0]);" );
has_all( 'ArrayRef', '... of a hash', "my \%h = (k => 1); \@h{qw(k l)} = ([], []);\nmain::PROBE(0, \$h{k});" );
has_all( 'ArrayRef', 'a refill of the arguments', "sub f { \@_ = ([]); return \$_[0] }\nmy \$x = f(1);\nmain::PROBE(0, \$x);" );
has_all( 'Str', 'what comes after a slice', "my \@a = (1, 2); (\@a[0, 1], my \$x) = ([], [], 'abc');\nmain::PROBE(0, \$x);" );

# --- the elements that a slice gives are those of its array or hash
gives( 'Int',       'a slice through a reference',              "my \$r = [1, []]; my (\$x, \$y) = \$r->@[0, 1];\n$see" );
gives( 'ArrayRef|Int|Undef', '... that a call gave',                     "sub r { return [[], 1] } my (\$x, \$y) = r()->@[0, 1];\n$see" );
gives( 'ArrayRef',  '... after a write to it',                  "my \$r = [1, 2]; \$r->[0] = []; my (\$x, \$y) = \$r->@[0, 1];\n$see" );
gives( 'ArrayRef|Str|Undef', '... that is one of two',          "my \$r = \@ARGV ? [1, 'a'] : [[], 'a']; my (\$x, \$y) = \$r->@[0, 1];\n$see" );
gives( 'Int|Undef',       'a map over a slice of a hash',      "my \%h = (a => 1); my (\$p, \$x) = map { \$_ } \@h{qw(a b)};\n$see" );
has_all( 'ArrayRef|Int',  'a loop over it writes them',        "my \%h = (a => 1); \$_ = [] for \@h{qw(a b)};\nmain::PROBE(0, \$h{a});" );
has_all( 'ArrayRef|Str',  '... and one over that of an array', "my \$r = [[], 2]; for my \$y (\@\$r[0, 1]) { \$y = 'u' }\nmain::PROBE(0, \$r->[0]);" );
gives( 'Scalar',          'a scalar is given what a file gives', "my \$x = do './no-such-file.pl';\n$see" );
has_all( 'ArrayRef|Int',  'and one over a list that has an array in it', "my \@a = (1); my \$y = 2; \$_ = [] for \@a, \$y;\nmain::PROBE(0, \$a[0]);" );
has_all( 'ArrayRef|Int',  '... or a choice of variables',      "my (\$p, \$q) = (1, 2); \$_ = [] for (\@ARGV ? \$p : \$q);\nmain::PROBE(0, \$q);" );

gives( 'Int', 'a test of an element of an array that is known late', "sub g { my (\$n) = \@_; my \@w = ( 1, 2 ); my \$k = \$n->[0];\nif ( \$k->[0] ) { my \$x = \$w[1];\n$see\ng(\$k) } return } g( [ [1] ] );" );

# --- a list that is only read is an array of its values
gives( 'Str|Undef', 'an element of what split gives',  "my \@w = split /,/, 'a,b'; my \$x = \$w[0];\n$see" );
gives( 'Int|Undef', '... of what sort gives, by a number that is not known', "my \@w = sort { \$a <=> \$b } 3, 1; my \$x = \$w[\@ARGV];\n$see" );
gives( 'Int',       '... by its place',                "my \@w = sort { \$a <=> \$b } 3, 1; my \$x = \$w[1];\n$see" );
gives( 'ArrayRef|Int', '... of what reverse gives',  "my \@w = reverse 1, []; my \$x = \$w[0];\n$see" );
gives( 'Str',       '... of what a sub gives',         "sub f { return ( 1, 'a' ) }\nmy \@w = f(); my \$x = \$w[1];\n$see" );
gives( 'Undef',     '... past its end',                "sub f { return ( 1, 'a' ) }\nmy \@w = f(); my \$x = \$w[2];\n$see" );
has_all( 'ArrayRef', 'what a loop over it writes',     "for my \$x ( split /,/, 'a,b' ) { \$x = [];\n$see }" );
has_all( 'ArrayRef', '... by a sub',                   "sub f { \$_[0] = []; return }\nfor my \$x ( split /,/, 'a,b' ) { f(\$x);\n$see }" );
gives( 'Str', 'a new value that a loop is over', "my \$r = [1]; for my \$k ( ref \$r ) { my \$x = \$k;\n$see }" );
gives( 'Str', '... that is a constant',          "for my \$k ( lc 'A' ) { my \$x = \$k;\n$see }" );

# --- an element that is written through a reference made before the array moved
my $seen = 'main::PROBE(0, $b[0]);';
gives( 'Int',           'an element that was absent, shifted off', "my \@b = (undef, 5, []); my \$o = \\\$b[0]; \$b[0] //= shift \@b;\n$seen" );
gives( 'Undef',         'written where it is',                     "my \@b = (1, 5); my \$r = \\\$b[0]; \${ \\\$b[0] } = undef;\n$seen" );
has_all( 'Int|ArrayRef', 'a shift that may not have run',          "my \@b = (undef, 5, []); shift \@b if \@ARGV; my \$o = \\\$b[0]; \$b[0] //= shift \@b;\nmain::PROBE(0, \$b[0]);" );
has_all( 'Str',          'one put in front',                       "my \@b = (undef, 5, []); my \$o = \\\$b[0]; \$b[0] //= do { unshift \@b, 'a'; [] };\n$seen" );
has_all( 'ArrayRef',     '... and the element behind it',          "my \@b = (undef, 5); my \$o = \\\$b[0]; \$b[0] //= do { unshift \@b, 'a'; [] };\nmain::PROBE(0, \$b[1]);" );
has_all( 'Undef',        'an array that was emptied',              "my \@b = (undef, 5); my \$o = \\\$b[0]; \$b[0] //= do { \@b = (); [] };\n$seen" );

done_testing;
