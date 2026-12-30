# ABOUTME: Chalk::IR::Analysis::Flow on calls: what a parameter is given, what a call gives in each context,
# ABOUTME: the values of a list by their position, and which method an object's class has.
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
my $see = "main::PROBE(0, \$x);";

# --- what a parameter is given
gives( 'Int',          'a parameter has its argument',          "sub f (\$x) {\n$see\n} f(1);" );
gives( 'ArrayRef|Int', 'of every call',                         "sub f (\$x) {\n$see\n} f(1); f([]);" );
gives( 'ArrayRef',     'each its own',                          "sub f (\$y, \$x) {\n$see\n} f(1, []);" );
gives( 'ArrayRef|Int', 'or its default, if it may be missing',  "sub f (\$x = []) {\n$see\n} f(1); f();" );
gives( 'Int',          'which every call gives it here',        "sub f (\$x = []) {\n$see\n} f(1); f(2);" );
# (that the test leaves no undef is what a Pi node says)
gives( 'ArrayRef|Int|Undef', 'and a //= one if it may be undef', "sub f (\$x //= []) {\n$see\n} f(1); f(undef);" );
gives( 'Int',          'by an array in the list',               "sub f (\$x) {\n$see\n} my \@a = (1); f(\@a);" );
gives( 'ArrayRef',     'before an array in the list',           "sub f (\$x, \@r) {\n$see\n} my \@a = (1); f([], \@a);" );
gives( 'Int|Undef',    'copied out of \@_',                     "sub f { my (\$x) = \@_;\n$see\n} f(1); f();" );
gives( 'Int',          'every call gives one',                  "sub f { my (\$y, \$x) = \@_;\n$see\n} f([], 1); f([], 2, []);" );
gives( 'ArrayRef',     'shifted off',                           "sub f { my \$x = shift; my (\$y) = \@_;\n$see\n} f([], 2);" );
gives( 'Int',          'and what is left',                      "sub f { my \$y = shift; my (\$x) = \@_;\n$see\n} f([], 2);" );
gives( 'ArrayRef|Int', 'written through \@_, by the sub',       "sub f { \$_[0] = [] } my \$x = 1; f(\$x);\n$see" );
gives( 'Int',          'a closure\'s parameter',                "my \$f = sub (\$x) {\n$see\n}; \$f->(1);" );
gives( 'ArrayRef|Int', 'and of &f, what the caller was given',  "sub f { my (\$x) = \@_;\n$see\n} sub g { &f } g(1); g([]);" );

# --- what a call gives
gives( 'Int',          'the value of the last statement',       "sub f { 1 } my \$x = f();\n$see" );
gives( 'ArrayRef|Int', 'or of any return',                      "sub f (\$n) { return [] if \$n; 1 } my \$x = f(rand);\n$see" );
gives( 'Int',          'its own parameter',                     "sub f (\$n) { \$n } my \$x = f(1);\n$see" );
gives( 'Undef',        'nothing, where one is asked for',       "sub f { return } my \$x = f();\n$see" );
gives( 'ArrayRef',     'the last of a list, in scalar context', "sub f { return (1, []) } my \$x = f();\n$see" );
gives( 'Int',          'the count of an array',                 "sub f { my \@a = ([]); return \@a } my \$x = f();\n$see" );
gives( 'Int',          'wantarray says which',                  "sub f { return wantarray ? [] : 1 } my \$x = f();\n$see" );
gives( 'ArrayRef',     'in a list too',                         "sub f { return wantarray ? [] : 1 } my (\$x) = f();\n$see" );
gives( 'Int',          'a call in a return has its context',    "sub g { return wantarray ? [] : 1 } sub f { return g() } my \$x = f();\n$see" );
gives( 'Int',          'one that never comes back',             "sub f { die 'x' } my \$x = 1; if (rand > 2) { f(); \$x = [] }\n$see" );
gives( 'Int',          'by a code reference',                   "my \$f = sub { 1 }; my \$x = \$f->();\n$see" );

# --- a list, by position
gives( 'ArrayRef',     'the second of a list',                  "sub f { return (1, []) } my (\$y, \$x) = f();\n$see" );
gives( 'Undef',        'past its end',                          "sub f { return (1, []) } my (\$y, \$z, \$x) = f();\n$see" );
gives( 'Int|Undef',    'of an empty one as well',               "sub f { return if rand > 1; return (1, 2) } my (\$x) = f();\n$see" );
gives( 'ArrayRef|Undef', 'an element of a literal',             "my \@a = (1, []); my \$x = \$a[1];\n$see" );
gives( 'ArrayRef|Int|Undef', 'but not after a shift',           "my \@a = (1, []); shift \@a; my \$x = \$a[0];\n$see" );
gives( 'ArrayRef|Int|Undef', 'nor where one was written',       "my \@a; \$a[0] = 1; \$a[1] = []; shift \@a; my \$x = \$a[0];\n$see" );
gives( 'ArrayRef|Undef', 'of an array in an array',             "my \$r = [1, []]; my \$x = \$r->[1];\n$see" );

# --- a method, by the class of the object
my $two = "package A { sub new (\$c) { return bless {}, \$c } sub m (\$s) { return 1 } } package B { sub new (\$c) { return bless [], \$c } sub m (\$s) { return [] } }\n";
gives( 'Int',          'a method of its class',                 "$two my \$x = A->new->m;\n$see" );
gives( 'ArrayRef|Int', 'or of either',                          "$two my \$o = rand > 1 ? A->new : B->new; my \$x = \$o->m;\n$see" );
gives( 'Int',          'by a name in a variable',               "$two my \$n = 'A'; my \$x = \$n->m;\n$see" );
gives( 'ArrayRef|Int', 'which may be any',                      "$two my \$n = \$ARGV[0]; my \$x = \$n->m;\n$see" );
gives( 'ArrayRef|Int', 'blessed twice',                         "$two my \$o = A->new; bless \$o, 'B'; my \$x = \$o->m;\n$see" );
gives( 'Int',          'of the class above',                    "class P { method m { 1 } } class Q :isa(P) { } class R { method m { [] } }\nmy \$x = Q->new->m;\n$see" );
gives( 'CodeRef|False|Undef', 'can',                            "$two my \$x = A->can('m');\n$see" );
gives( 'Boolean',      'and isa',                               "$two my \$x = A->new->isa('B');\n$see" );

done_testing;
