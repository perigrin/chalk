# ABOUTME: Chalk::IR::Analysis::Flow on places: variables that closures and packages share, elements, fields,
# ABOUTME: and what a write by one name does to a read by another.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::FlowCase qw(wire_of graphs probed);
use Chalk::IR::Analysis::Flow;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# gives(TYPE, NAME, SOURCE): the one probe of the program is given a value of that type.
my sub gives ( $type, $name, $source ) {
    my $graphs = graphs( wire_of("use v5.42; no warnings; use feature 'class';\n$source\n") );
    my $flow   = Chalk::IR::Analysis::Flow->run($graphs);
    my $at     = probed( $graphs, $flow )->{0} // die "$name: no probe\n";
    is( $flow->joined( map { $_->@* } @$at )->text, $type, $name );
}

# --- a variable that a closure shares
my $f = 'my $x = 1; my $f = sub { $x = [] };';
gives( 'Int',          'a closure that has not run',        "$f\nmain::PROBE(0, \$x);\n\$f->();" );
gives( 'ArrayRef|Int', 'and one that may have',             "$f \$f->();\nmain::PROBE(0, \$x);" );
gives( 'Int',          'one that writes something else',    "$f my \$y; my \$g = sub { \$y = 2 }; \$g->();\nmain::PROBE(0, \$x);\n\$f->();" );
gives( 'Str',          'a write after it is what is there', "$f \$f->(); \$x = 'abc';\nmain::PROBE(0, \$x);" );
gives( 'ArrayRef|Int', 'the closure starts with any write', "my \$x = 1; my \$f = sub {\nmain::PROBE(0, \$x);\n\$x = [] }; \$f->();" );
gives( 'ArrayRef|Int', 'a closure that calls another',      "$f my \$g = sub { \$f->() }; \$g->();\nmain::PROBE(0, \$x);" );

# --- a package variable
gives( 'Int',              'a package variable just written', "our \$g; \$g = 1;\nmain::PROBE(0, \$g);" );
gives( 'Int|Undef',        'read by a sub',                   "our \$g; sub f {\nmain::PROBE(0, \$g);\n} \$g = 1; f();" );
gives( 'ArrayRef|Int|Undef', 'written by a sub that is called', "our \$g; sub f { \$g = [] } \$g = 1; f();\nmain::PROBE(0, \$g);" );
gives( 'Int',              'local gives the old value back',  "our \$g; \$g = 1; { local \$g = []; }\nmain::PROBE(0, \$g);" );

# --- a reference to a variable
gives( 'ArrayRef',     'written through a reference, for sure not', "my \$x = 1; my \$r = \\\$x; \$\$r = [];\nmain::PROBE(0, \$\$r);" );
gives( 'ArrayRef',     'and seen by its name',                      "my \$x = 1; my \$r = \\\$x; \$\$r = [];\nmain::PROBE(0, \$x);" );
gives( 'Int',          'another variable is not',                   "my \$x = 1; my \$y = 2; my \$q = \\\$x; my \$r = \\\$y; \$\$r = [];\nmain::PROBE(0, \$\$q);" );
gives( 'ScalarRef',    'the reference itself',                      "my \$x = 1;\nmain::PROBE(0, \\\$x);" );
gives( 'ArrayRef',     'to an array',                               "my \@x = (1);\nmain::PROBE(0, \\\@x);" );

# --- an element
my $h = 'my $h = {}; $h->{a} = 1; $h->{b} = [];';
gives( 'Int',                'by a constant key',                 "$h\nmain::PROBE(0, \$h->{a});" );
gives( 'ArrayRef',           'by a copy of the reference',        "$h my \$g = \$h; \$g->{a} = [];\nmain::PROBE(0, \$h->{a});" );
gives( 'ArrayRef|Int|Undef', 'by a key that is not known',        "$h\nmain::PROBE(0, \$h->{\$ARGV[0]});" );
gives( 'Str',                'after a write by one',              "$h my \$k = \$ARGV[0]; \$h->{\$k} = 'abc';\nmain::PROBE(0, \$h->{a});" );
gives( 'Str',                'the same key in a variable',        "$h my \$k = \$ARGV[0]; \$h->{\$k} = 'abc';\nmain::PROBE(0, \$h->{\$k});" );
gives( 'ArrayRef|Str|Undef', 'but not on the next turn',          "$h for my \$k (keys %\$h) {\nmain::PROBE(0, \$h->{\$k});\n\$h->{\$k} = 'abc' }" );
gives( 'Int|Undef',          'after a delete',                    "$h delete \$h->{b};\nmain::PROBE(0, \$h->{a});" );
gives( 'Int',                'another hash is not this one',      "$h my \$g = {}; \$g->{a} = [];\nmain::PROBE(0, \$h->{a});" );
gives( 'Int|Undef', 'a hash filled from a list, after a delete', "my %h = (id => 1, tags => []); delete \$h{x};\nmain::PROBE(0, \$h{id});" );
# An element that a hash is made with is there, until something may take it away.
for my $is (
    [ 'Int',           'my %h = (a => 1);' ],
    [ 'Int',           'my $h = { a => 1 };',                                         '$h->{a}' ],
    [ 'Int',           'my %h = (a => 1); if (@ARGV) { $h{a} = 9 }' ],
    [ 'Int',           'my %h = (a => 1); if (@ARGV) { $h{b} = [] }' ],
    [ 'Str',           'sub more { return (a => "x") } my %h = (a => 1, more());' ],
    [ 'Undef',         'my %h = (a => 1);',                                           '$h{b}' ],
    [ 'Int|Undef',     'my %h = (a => @ARGV ? 1 : undef);' ],
    [ 'Int|Undef',     'my %h = (a => 1); delete $h{a} if @ARGV;' ],
    [ 'Int|Undef',     'my %h = (a => 1); delete $h{ $ARGV[0] };' ],
    [ 'Int|Undef',     'my %h = (a => 1); %h = () if @ARGV;' ],
    [ 'Int|Undef',     'my %h = (a => 1); undef %h if @ARGV;' ],
    [ 'Int|Undef',     'my %h = (a => 1); my $r = \%h; delete $r->{a};' ],
    [ 'Int|Undef',     'my %h = (a => 1); my $f = sub { delete $h{a} }; $f->();' ],
    [ 'Int|Undef',     'sub f ($r) { delete $r->{a} } my %h = (a => 1); f(\%h);' ],
    [ 'Int|Undef',     'my %h = (a => 1); { delete local $h{a}; print 1; }' ],
    [ 'Int|Undef',     'my $h = @ARGV ? { a => 1 } : {};',                            '$h->{a}' ],
    [ 'Str|Undef',     'sub some { return @_ } my %h = (some(@ARGV), a => 1, 5);' ],
) {
    my ( $type, $source, $read ) = $is->@*;
    gives( $type, "$source " . ( $read // '' ), "$source\nmain::PROBE(0, " . ( $read // '$h{a}' ) . ");" );
}
gives( 'Int',       'a hash that a loop makes anew',      "for my \$n (1 .. 3) { my %h = (a => 1);\nmain::PROBE(0, \$h{a});\ndelete \$h{a}; }" );
gives( 'Int|Undef', '... and one an older name leads to', "my \@k; for my \$n (1 .. 3) { my %h = (a => 1); push \@k, \\%h; delete \$k[0]{a};\nmain::PROBE(0, \$h{a});\n}" );
gives( 'ArrayRef', 'after a shift another one is there', "my \@a = (1, []); shift \@a;\nmain::PROBE(0, \$a[0]);" );
gives( 'Int',                'a push moves none',                 "my \@a; \$a[0] = 1; push \@a, [];\nmain::PROBE(0, \$a[0]);" );
gives( 'ArrayRef|Int|Undef', 'but the last is another',           "my \@a; \$a[-1] = 1 if \@a; push \@a, []; push \@a, 1;\nmain::PROBE(0, \$a[-1]);" );
gives( 'Int|Undef',          'an element of an element',          "my \$h = { a => { n => 1 } };\nmain::PROBE(0, \$h->{a}{n});" );
gives( 'ArrayRef|Int', 'through a loop over the elements',  "my \@a = (1, 2); for my \$e (\@a) { \$e = [] }\nmain::PROBE(0, \$a[0]);" );
gives( 'ArrayRef|Int',       'and over variables',                "my \$x = 1; for my \$e (\$x) { \$e = [] }\nmain::PROBE(0, \$x);" );

gives( 'HashRef|Undef', 'a hash has the elements of the one it is a copy of', "my \%h = ( a => 1, b => {} ); my \%g = \%h;\nmain::PROBE(0, \$g{b});" );

gives( 'Int|Undef', 'a write by index leaves holes, that a loop meets', "my \@a; \$a[2] = 1; for my \$e (\@a) {\nmain::PROBE(0, \$e);\n}" );
gives( 'Int|Undef', 'and a delete does',                               "my \@a = (1, 2, 3); delete \$a[1]; for my \$e (\@a) {\nmain::PROBE(0, \$e);\n}" );
gives( 'Int|Undef', 'and a longer length',                             "my \@a = (1, 2, 3); \$#a = 5; for my \$e (\@a) {\nmain::PROBE(0, \$e);\n}" );
gives( 'Int',       'but a shift leaves none',                         "my \@a = (1, 2, 3); shift \@a; for my \$e (\@a) {\nmain::PROBE(0, \$e);\n}" );
gives( 'Int',       'values of a hash are not its keys',              "my \%h = (a => 1); for my \$e (values \%h) {\nmain::PROBE(0, \$e);\n}" );

# --- a sub by its name
gives( 'CodeRef',      'a reference to a sub',         "sub f { return } my \$r = \\\&f;\nmain::PROBE(0, \$r);" );
gives( 'ArrayRef|Int', 'a call through it writes',     "my \$x = 1; sub f { \$x = []; return } my \$r = \\\&f; \$r->();\nmain::PROBE(0, \$x);" );
gives( 'Str',          'and by a name it was given',   "my \$x = 1; sub f { return } { no warnings; no strict; *f = sub { \$x = 'abc'; return }; } f();\nmain::PROBE(0, \$x);" );
gives( 'Int',          'a sub that is not called',     "my \$x = 1; sub f { \$x = []; return } my \$r = \\\&f; my \$y = \$x;\nmain::PROBE(0, \$y);" );

{
    # (which is not one that cannot be read, also where the call is looked at before the name has its sub)
    my $graphs = graphs( wire_of("use v5.42; my \$x = 1; { no warnings; no strict; *k = sub { \$x = 'abc'; return }; } k();\nmain::PROBE(0, \$x);\n") );
    my %seen;
    srand 1;
    for ( 1 .. 20 ) {
        my $flow = Chalk::IR::Analysis::Flow->run( $graphs, pick => sub ($n) { int rand $n } );
        $seen{ $flow->joined( map { $_->@* } probed( $graphs, $flow )->{0}->@* )->text } = 1;
    }
    is( join( ' ', sort keys %seen ), 'Str', 'in any order' );
}

# --- subs that perl calls
gives( 'ArrayRef|Int|Undef', 'a comparator writes as the sort runs', "our \$x = 1; my \@s = sort { \$x = []; 0 } 3, 2;\nmain::PROBE(0, \$x); print \@s;" );
gives( 'ArrayRef|HashRef|Undef', 'and has two of its elements', "sub by {\nmain::PROBE(0, \$a);\nreturn 0 } my \@s = sort by [], {}; print \@s;" );
gives( 'ArrayRef|Int', 'a signal handler, by its name',        "my \$x = 1; sub h { \$x = []; return } \$SIG{USR1} = 'h'; \$x = 2;\nmain::PROBE(0, \$x);" );

# --- a field
my $c = 'class P { field $n; ADJUST { $n = 1 } method set { $n = []; return } method get {';
gives( 'ArrayRef|Int|Undef', 'a field has what any method writes', "$c\nmain::PROBE(0, \$n);\nreturn } } P->new->get;" );
gives( 'Int',          'and what this one has written',      "$c \$n = 2;\nmain::PROBE(0, \$n);\nreturn } } P->new->get;" );

# --- a DESTROY may run at any time
gives( 'ArrayRef|Int', 'what a DESTROY writes is in every version', "our \$g; sub K::DESTROY { \$g = [] } my \$o = bless {}, 'K'; \$g = 1;\nmain::PROBE(0, \$g);" );

# --- what bless marks
gives( 'Blessed[Ref[Hash]]',         'what bless gives',                 "main::PROBE(0, bless {}, 'K');" );
gives( 'Blessed[Ref[Array]]',        'every reference to it sees that', "my \$r = []; my \$q = \$r; bless \$q, 'K';\nmain::PROBE(0, \$r);" );
gives( 'HashRef',                    'and no other does',                "my \$r = []; my \$q = {}; bless \$r, 'K';\nmain::PROBE(0, \$q);" );

# --- without strict refs, text names a variable of the program
my $see   = 'main::PROBE(0, $x);';
my $named = "our \$s = []; our \$t = 1; my \$n = \@ARGV ? 's' : 't'; no strict 'refs';";
gives( 'Scalar',       'a variable read by a name in a string',   "$named my \$x = \$\$n;\n$see" );
gives( 'Str',          '... written by it',                       "$named \$\$n = 'abc'; my \$x = \$t;\n$see" );
gives( 'ArrayRef|Str', '... and so may be any other',             "$named \$\$n = 'abc'; my \$x = \$s;\n$see" );
gives( 'ArrayRef',     '... but no `my` variable is',             "$named my \$x = []; \$\$n = 'abc';\n$see" );
gives( 'None',         'with strict refs that dies',              "use strict 'refs'; our \$t = 1; my \$x = \${ \@ARGV ? 's' : 't' };\n$see" );
# --- a list that is in another order, or a part of one, has the variables themselves
my $two = 'sub f { $_[0] = [] } my @a = (2); push @a, 1;';
gives( 'Str|Undef',          'an element written through a sort',     "$two \$_ = 'a' for sort { \$a <=> \$b } \@a;\nmain::PROBE(0, \$a[0]);" );
gives( 'ArrayRef|Int|Undef', '... by a sub that is given it',         "$two f( sort { \$a <=> \$b } \@a );\nmain::PROBE(0, \$a[0]);" );
gives( 'ArrayRef|Int|Undef', '... through a reverse',                 "$two f( reverse \@a );\nmain::PROBE(0, \$a[0]);" );
gives( 'ArrayRef|Int|Undef', '... of a sort',                         "$two f( reverse sort \@a );\nmain::PROBE(0, \$a[0]);" );
gives( 'ArrayRef|Int|Undef', '... through a grep',                    "$two f( grep { \$_ > 1 } \@a );\nmain::PROBE(0, \$a[0]);" );
gives( 'Int',                '... but a map gives values of its own', "$two f( map { \$_ + 1 } \@a );\nmain::PROBE(0, \$a[0]);" );
gives( 'ArrayRef|Int', '... and through both, for values',     "sub f { \$_[0] = [] } my %h = (a => 3); f( sort grep { \$_ } values %h );\nmain::PROBE(0, \$h{a});" );
gives( 'Str',                '... in a loop',                         "my %h = (a => 3); \$_ .= 'w' for sort grep { \$_ } values %h;\nmain::PROBE(0, \$h{a});" );
gives( 'Str|Undef',          'an item of a hash in a list may be a key', "my %h = (a => 1); my \$x; \$x = \$_ for grep { \$_ } %h;\n$see" );

# --- a part of a string, and an array's last index, may be written through another name
gives( 'Str',                'a variable whose substr a loop writes',  "my \$x = 1; \$_ .= 'b' for substr(\$x, 0, 1);\n$see" );
gives( 'Str',                '... in another sub',                     "sub f { \$_[0] = 'b' } my \$x = 1; f(\$_) for substr(\$x, 0, 1);\n$see" );
gives( 'ArrayRef|Str|Undef', 'an array whose last index a loop sets',  "my \@a = (1, 'a'); \$_ = 0 for \$#a; push \@a, [];\nmain::PROBE(0, \$a[1]);" );
gives( 'Int|Undef',          '... and one it keeps',                   "my \@a = (1); \$_ = 5 for \$#a;\nmain::PROBE(0, \$a[0]);" );
gives( 'Str',                'an element in an arm of a list',         "my %h = (a => 1); \$_ .= 'y' for 1, \$h{a} // ();\nmain::PROBE(0, \$h{a});" );
gives( 'ArrayRef|Int',       'a tested variable that a sub is given',  "sub f { \$_[0] = [] } my \$x = \@ARGV ? 1 : undef; if (defined \$x) { f(\$x);\n$see\n}" );
gives( 'Str',                '... and a variable',                     "my \$x = 1; \$_ .= 'y' for 2, \@ARGV ? (\$x, 2) : ();\n$see" );
gives( 'Int|Undef',          'an element that is not there, in a loop', "our \@a = (1); for my \$x (\$a[0], \$a[2]) {\n$see\n}" );
gives( 'Str',                'a variable of a closure in a closure, with a hash of the outermost',
    "my %h = (n => 0); my \$f = sub { my \$v = \$h{n}; my \$x = 1; my \$g = sub { \$h{k} = \$v;\n$see\n\$x = 'a' }; \$g->(); \$g->() }; \$f->();" );

# --- what perl does itself to a variable
gives( 'DualVar|Int',        'a variable of perl gives what perl has',  "\$! = 2; my \$x = \$!;\n$see" );
gives( 'Str',                'utf8::encode writes text',               "my \$x = 1; utf8::encode(\$x);\n$see" );
gives( 'Str|Undef',          '... or leaves an undef',                 "my \$x = \@ARGV ? 1 : undef; utf8::upgrade(\$x);\n$see" );
gives( 'Str|Undef',          'an element that is $_, written by a sub', "sub f { \$_ .= '!' } my \@a = (1, 2); for (\@a) { f();\nmain::PROBE(0, \$a[0]);\n}" );
gives( 'Str|Undef',          '... of a sorted list',                   "sub f { \$_ .= '!' } my \@a = (2, 1); f() for sort \@a;\nmain::PROBE(0, \$a[0]);" );

# --- a variable that nothing is stored in where it is declared
gives( 'Undef',     'a variable that only a reference is made to',  "my \$r = \\my \$x;\nmain::PROBE(0, \$\$r);" );
gives( 'Undef',     '... read by its name',                         "my \$r = \\my \$x;\nmain::PROBE(0, \$x);" );
gives( 'Int|Undef', '... that is stored in later',                  "my \$r = \\my \$x; my \$f = sub {\nmain::PROBE(0, \$\$r);\n}; \$f->(); \$x = 5; \$f->();" );
gives( 'Undef',     '... of a list of them',                        "my \@r = \\my (\$x, \$y);\nmain::PROBE(0, \${\$r[1]});" );
gives( 'Int|Undef', 'one that is handed to a sub',                  "sub f { \$_[0] = 3 if \@ARGV } f(my \$x);\nmain::PROBE(0, \$x);" );
gives( 'Int',       'one that has its value first',                 "my \$x = 1; my \$r = \\\$x; for my \$i (1 .. 3) { \$x = 2 } if (\@ARGV) { \$x = 4 }\nmain::PROBE(0, \$\$r);" );

# --- an array takes the rest of a list: what is after it gets nothing
gives( 'Undef', 'a scalar after it',             "my (\$x, \@r, \$z) = f(); sub f { return (1, 2) }\nmain::PROBE(0, \$z);" );
gives( 'Undef', '... that had a value',          "my \@r; my \$z = 1; (\@r, \$z) = f(); sub f { return (1, 2) }\nmain::PROBE(0, \$z);" );
gives( 'Undef', 'an element after it',           "my \@r; my \@z = (1); (\@r, \$z[0]) = f(); sub f { return (1, 2) }\nmain::PROBE(0, \$z[0]);" );
gives( 'Undef', 'an element of an array after it', "my \@r; my \@z = (1); (\@r, \@z) = f(); sub f { return (1, 2) }\nmain::PROBE(0, \$z[0]);" );
gives( 'Undef', 'an element of what is undef',   "sub f { return \$_[0]{name} } my \$u;\nmain::PROBE(0, f(\$u));" );

# --- what undef leads to is empty, without strict refs
gives( 'Undef', 'a scalar',                  "no strict 'refs'; my \$u; my \$x = \$\$u;\nmain::PROBE(0, \$x);" );
gives( 'Str',   'an empty list joined',      "no strict 'refs'; my \$u;\nmain::PROBE(0, join('-', \@\$u));" );
gives( 'Undef', 'an element of it',          "no strict 'refs'; my \$u; my (\$x) = \@\$u;\nmain::PROBE(0, \$x);" );

# --- a handle on a scalar: what is printed to it is text there, whenever that is
gives( 'Str|Undef', 'a variable that a handle writes into',     "open(my \$out, '>', \\my \$buf); print \$out 'x';\nmain::PROBE(0, \$buf);" );
gives( 'Str',       '... that has a value',                     "my \$buf = 1; open(my \$out, \@ARGV ? '>' : '>>', \\\$buf); print \$out 'x';\nmain::PROBE(0, \$buf);" );
gives( 'Int',       'one that a handle only reads',             "my \$buf = 1; open(my \$in, '<', \\\$buf);\nmain::PROBE(0, \$buf);" );

# --- a reference to a written list is one to each item
gives( 'Scalar',             'a reference to a choice of lists',       "my \$s = 5; my \@r = \\(\@ARGV ? (\$s, \$s) : ());\nmain::PROBE(0, \$r[1]);" );
gives( 'ArrayRef|Int',       '... may write their items',              "my \$s = 5; my \@r = \\(\@ARGV ? (\$s, \$s) : ()); \${\$r[1]} = [] if \@ARGV;\n" . 'main::PROBE(0, $s);' );
gives( 'ArrayRef',           '... but a choice of arrays gives those', "my \@a = (1); my \@b = (2); my \@r = \\(\@ARGV ? \@a : \@b);\nmain::PROBE(0, \$r[0]);" );

# --- the environment gives text, wherever an element of it stands
gives( 'Str|Undef',    'an element of %ENV',                      "my \$x = \$ENV{HOME};\n$see" );
gives( 'Str|Undef',    '... that a sub is given',                 "sub f { return \$_[0] }\nmy \$x = f( \$ENV{HOME} );\n$see" );

# --- a glob's slots and a package's symbol table are not a hash that nothing fills
gives( 'Scalar',   'a slot of a glob',               "sub f { return [1] }\nmy \$x = *f{CODE};\n$see" );
gives( 'Scalar',   'a glob in the symbol table',     "sub f { return [1] }\nmy \$x = \$main::{f};\n$see" );
gives( 'Int',      '... or by that of a glob in a variable', "sub f (\$x) {\n$see\nreturn [1] }\nmy \$g = \\*f; my \$y = *{\$g}{CODE}->(1);" );
gives( 'Int',      'a call by such a slot runs the sub', "sub f (\$x) {\n$see\nreturn [1] }\nmy \$y = *f{CODE}->(1);" );

# --- perl numbers the fields of a class after those of its parent
my $child = 'class P { field $p = 1; field $q = 2; method sum { return $p + $q } } class C :isa(P) { field $one = 5; field $two; field @many; field %by; field $last = 9;';
gives( 'Int',         'the first field of a class with a parent', "$child method set (\$v) { \$last = \$v; \@many = (\$v) } method get {\nmain::PROBE(0, \$one);\n} } C->new->get; C->new->set('x')" );
gives( 'ArrayRef|Int', '... a scalar where the parent has none',  "$child method set (\$v) { \$last = \$v; return } method get {\nmain::PROBE(0, \$last);\n} } C->new->set([]); C->new->get" );
gives( 'Int|Undef',   '... an element of its array',              "$child method set (\$v) { \@many = (\$v); return } method get {\nmain::PROBE(0, \$many[0]);\n} } my \$c = C->new; \$c->set(3); \$c->get" );

done_testing;
