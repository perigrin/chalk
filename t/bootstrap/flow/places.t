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
gives( 'Int|Undef',          'a hash filled from a list',         "my %h = (id => 1, tags => []); delete \$h{x};\nmain::PROBE(0, \$h{id});" );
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
gives( 'ArrayRef|Blessed[Ref[Array]]', 'every reference to it sees that', "my \$r = []; my \$q = \$r; bless \$q, 'K';\nmain::PROBE(0, \$r);" );
gives( 'HashRef',                    'and no other does',                "my \$r = []; my \$q = {}; bless \$r, 'K';\nmain::PROBE(0, \$q);" );

# --- without strict refs, text names a variable of the program
my $see   = 'main::PROBE(0, $x);';
my $named = "our \$s = []; our \$t = 1; my \$n = \@ARGV ? 's' : 't'; no strict 'refs';";
gives( 'Scalar',       'a variable read by a name in a string',   "$named my \$x = \$\$n;\n$see" );
gives( 'Str',          '... written by it',                       "$named \$\$n = 'abc'; my \$x = \$t;\n$see" );
gives( 'ArrayRef|Str', '... and so may be any other',             "$named \$\$n = 'abc'; my \$x = \$s;\n$see" );
gives( 'ArrayRef',     '... but no `my` variable is',             "$named my \$x = []; \$\$n = 'abc';\n$see" );
gives( 'None',         'with strict refs that dies',              "use strict 'refs'; our \$t = 1; my \$x = \${ \@ARGV ? 's' : 't' };\n$see" );
# --- the environment gives text, wherever an element of it stands
gives( 'Str|Undef',    'an element of %ENV',                      "my \$x = \$ENV{HOME};\n$see" );
gives( 'Str|Undef',    '... that a sub is given',                 "sub f { return \$_[0] }\nmy \$x = f( \$ENV{HOME} );\n$see" );

# --- a glob's slots and a package's symbol table are not a hash that nothing fills
gives( 'Scalar',   'a slot of a glob',               "sub f { return [1] }\nmy \$x = *f{CODE};\n$see" );
gives( 'Scalar',   'a glob in the symbol table',     "sub f { return [1] }\nmy \$x = \$main::{f};\n$see" );
gives( 'Int',      '... or by that of a glob in a variable', "sub f (\$x) {\n$see\nreturn [1] }\nmy \$g = \\*f; my \$y = *{\$g}{CODE}->(1);" );
gives( 'Int',      'a call by such a slot runs the sub', "sub f (\$x) {\n$see\nreturn [1] }\nmy \$y = *f{CODE}->(1);" );

done_testing;
