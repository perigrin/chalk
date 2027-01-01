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
gives( 'ArrayRef|Int', 'and a //= one if it may be undef', "sub f (\$x //= []) {\n$see\n} f(1); f(undef);" );
gives( 'Int',          'by an array in the list',               "sub f (\$x) {\n$see\n} my \@a = (1); f(\@a);" );
gives( 'ArrayRef',     'before an array in the list',           "sub f (\$x, \@r) {\n$see\n} my \@a = (1); f([], \@a);" );
gives( 'Int|Undef',    'copied out of \@_',                     "sub f { my (\$x) = \@_;\n$see\n} f(1); f();" );
gives( 'Int',          'every call gives one',                  "sub f { my (\$y, \$x) = \@_;\n$see\n} f([], 1); f([], 2, []);" );
gives( 'ArrayRef',     'shifted off',                           "sub f { my \$x = shift; my (\$y) = \@_;\n$see\n} f([], 2);" );
gives( 'Int',          'and what is left',                      "sub f { my \$y = shift; my (\$x) = \@_;\n$see\n} f([], 2);" );
gives( 'ArrayRef|Int', 'written through \@_, by the sub',       "sub f { \$_[0] = [] } my \$x = 1; f(\$x);\n$see" );
gives( 'ArrayRef|Int',  'a sub that calls itself by __SUB__',    "use v5.42; sub f (\$n) { return \$n ? __SUB__->(0) : [] } my \$x = \@ARGV ? 1 : f(1);\n$see" );
gives( 'Str',          '... gives it other arguments',           "use v5.42; my \$f = sub (\$x) {\n$see\n__SUB__->('a') if \@ARGV }; \$f->(1);" );
gives( '(blessed)',    'a method\'s object, that a closure has', "use experimental 'class'; class T { method up () { my \$f = sub { return ref \$self }; \$f->(); my \$x = \$self;\n$see\n} } T->new->up;" );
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
# (subs that run each other in a circle share what is known of their writes: the circle grows, and is asked of before)
gives( 'Str|Undef',    'a write by one of a circle of subs',   "my \$x = 1; sub a1 { b1() if \$_[0]; return } sub b1 { c1(); a1(0); return } sub c1 { d1() if \@ARGV; b1() if \@ARGV > 1; return } sub d1 { \$x = 'a'; c1(); return }\na1(1);\n$see" );
gives( 'Int',          '... that none of them writes',         "my \$x = 1; my \$y = 1; sub a1 { b1() if \$_[0]; return } sub b1 { c1(); a1(0); return } sub c1 { \$y = 'a'; b1() if \@ARGV; return } sub e1 { \$x = 'a'; return }\na1(1);\n$see\ne1();" );
gives( 'Str|Undef',    'an element that a later argument writes', "my \%h = (a => 1); sub f { my (\$x, \$y) = \@_;\n$see\nreturn } my \%f = (go => sub { \$h{a} .= 'b'; 7 }); my \$f = \$f{go}; f(\$h{a}, \$f->());" );
gives( 'Str',          'after a block that a sub leaves',      "sub skip { last SKIP } SKIP: { skip(); } my \$x = 'a';\n$see" );
gives( 'Undef',        'and that a program has no caller',      "my \$x = wantarray;\n$see" );
gives( 'ArrayRef',     'in a list too',                         "sub f { return wantarray ? [] : 1 } my (\$x) = f();\n$see" );
gives( 'Int',          'a call in a return has its context',    "sub g { return wantarray ? [] : 1 } sub f { return g() } my \$x = f();\n$see" );
gives( 'Int',          'one that never comes back',             "sub f { die 'x' } my \$x = 1; if (rand > 2) { f(); \$x = [] }\n$see" );
gives( 'Int',          'by a code reference',                   "my \$f = sub { 1 }; my \$x = \$f->();\n$see" );

# --- a list, by position
gives( 'ArrayRef',     'the second of a list',                  "sub f { return (1, []) } my (\$y, \$x) = f();\n$see" );
gives( 'Undef',        'past its end',                          "sub f { return (1, []) } my (\$y, \$z, \$x) = f();\n$see" );
gives( 'Int|Undef',    'of an empty one as well',               "sub f { return if rand > 1; return (1, 2) } my (\$x) = f();\n$see" );
gives( 'ArrayRef',     'an element of a literal',             "my \@a = (1, []); my \$x = \$a[1];\n$see" );
gives( 'ArrayRef',     'after a shift',           "my \@a = (1, []); shift \@a; my \$x = \$a[0];\n$see" );
gives( 'ArrayRef',     'and where one was written',       "my \@a; \$a[0] = 1; \$a[1] = []; shift \@a; my \$x = \$a[0];\n$see" );
gives( 'ArrayRef',     'of an array in an array',             "my \$r = [1, []]; my \$x = \$r->[1];\n$see" );

# --- the list that a builtin or an operator gives
gives( 'Int',          'a sorted list has what was sorted',     "my \@a = (3, 1); my (\$x) = sort { \$a <=> \$b } \@a;\n$see" );
gives( 'ArrayRef|Int', 'so has one reversed',             "my \@a = (3, []); my (\$x) = reverse \@a;\n$see" );
gives( 'Str|Undef',    'the keys of a hash are text',           "my \%h = (n => []); my (\$x) = keys \%h;\n$see" );
gives( 'ArrayRef|Undef', 'its values are its own',              "my \%h = (n => []); my (\$x) = values \%h;\n$see" );
gives( 'ArrayRef|Int|Undef', 'splice gives elements',           "my \@a = (1, []); my (\$x) = splice \@a, 0, 1;\n$see" );
gives( 'Int|Undef',    'and what is declared of its values',    "my (\$x) = localtime;\n$see" );
gives( 'Str|Undef',    'as split has, with the groups',         "my (\$x) = split /(,)|(;)/, 'a,b';\n$see" );
gives( 'ArrayRef',     'a list picked from',                    "my \$x = (7, [], 9)[1];\n$see" );
gives( 'Int',          'an array picked from',            "my \@a = (1, []); my (\$y, \$x) = \@a[1, 0];\n$see" );
gives( 'ArrayRef|Undef', 'a hash picked from',                  "my \%h = (n => []); my (\$y, \$x) = \@h{'n', 'o'};\n$see" );
gives( 'Int',          'a list repeated',                       "my (\$y, \$z, \$x) = (1, []) x 2;\n$see" );
gives( 'ArrayRef|Int|Undef', 'any number of times',             "my (\$y, \$z, \$x) = (1, []) x \@ARGV;\n$see" );

# --- what a builtin gives of a tied thing is what the method gives
my $tie = "use feature 'bareword_filehandles'; package H { sub TIEHANDLE { bless [] } sub TIEHASH { bless [] } sub TIEARRAY { bless [] } }\n";
gives( 'Scalar',       'a line of a tied handle',              "$tie tie *IN, 'H'; my \$x = <IN>;\n$see" );
gives( 'Scalar',       'printing to one',                      "$tie tie *IN, 'H'; my \$x = print {*IN} 1;\n$see" );
gives( 'Scalar',       'closing one',                          "$tie tie *IN, 'H'; my \$x = close(*IN);\n$see" );
gives( 'Scalar',       'what is read from one',                "$tie tie *IN, 'H'; my \%h = (f => 1); read(*IN, \$h{f}, 1); my \$x = \$h{f};\n$see" );
gives( 'Scalar',       'a key of a tied hash',                 "$tie tie my \%h, 'H'; my (\$x) = keys \%h;\n$see" );
gives( 'Scalar',       'a key in a foreach',                   "$tie tie my \%h, 'H'; my \$x; for my \$k (keys \%h) { \$x = \$k }\n$see" );
gives( 'Scalar',       'a key that each gives',                "$tie tie my \%h, 'H'; my \$x = each \%h;\n$see" );
gives( 'Scalar',       'an element shifted off a tied array',  "$tie tie my \@a, 'H'; my \$x = shift \@a;\n$see" );
gives( 'Scalar',       'an element of a tied array by place',  "$tie tie my \@a, 'H'; my (\$x) = \@a;\n$see" );
gives( 'Scalar',       'an element in a foreach over one',     "$tie tie my \@a, 'H'; my \$x; for my \$e (\@a) { \$x = \$e }\n$see" );
gives( 'Scalar',       'a value of a tied hash',               "$tie tie my \%h, 'H'; my (\$x) = values \%h;\n$see" );
gives( 'Boolean|Undef', 'what print gives',                    "my \$x = print 1;\n$see" );

# --- what a builtin puts in its operands
gives( 'GlobRef|Undef', 'open puts a handle',                  "my \%h; open \$h{f}, '<', 'f'; my \$x = \$h{f};\n$see" );
gives( 'GlobRef|Undef', 'opendir too',                         "my \%h; opendir \$h{f}, 'f'; my \$x = \$h{f};\n$see" );
gives( 'GlobRef|Undef', 'pipe puts two',                       "my \%h; pipe \$h{f}, \$h{g}; my \$x = \$h{g};\n$see" );
gives( 'Str',          'read puts text',                      "my \%h = (f => 1); read *STDIN, \$h{f}, 1; my \$x = \$h{f};\n$see" );
gives( 'Str|Undef',    'a key that each gives of a plain hash', "my \%h = (a => 1); my \$x = each \%h;\n$see" );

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

# --- a call of a value that is no reference to a sub, and yet runs one
gives( 'ArrayRef|Undef', 'a call of a glob in a variable',       "sub f { [] } my \$g = \@ARGV ? *f : *f2; my \$x = \$g->();\n$see" );

# --- the subs that a class overloads its operators with
sub overloading ( $key, $body, $then ) { return "package K { use overload '$key' => 'does';\nsub new { bless [7], 'K' }\nsub does { my (\$me, \$other, \$swapped) = \@_;\n$body } }\nmy \$k = K->new;\n$then" }
my $k_plus  = "my \$x = \$k + 5;\nmy \$y = 'a' + \$k;";
gives( 'Blessed[Ref[Array]]', 'the sub of a conversion has the object', overloading( '""', "my \$x = \$me;\n$see\nreturn 'k';", 'my $t = "$k";' ) );
gives( 'Undef',        '... and no other operand',              overloading( '""', "my \$x = \$other;\n$see\nreturn 'k';", 'my $t = "$k";' ) );
gives( 'Blessed[Ref[Array]]', 'and one of an operator',         overloading( '+', "my \$x = \$me;\n$see\nreturn [];", $k_plus ) );
gives( 'Str',          '... with the other operand',            overloading( '+', "my \$x = \$other;\n$see\nreturn [];", $k_plus ) );
gives( 'Boolean|Undef', '... and whether they were swapped',    overloading( '+', "my \$x = \$swapped;\n$see\nreturn [];", $k_plus ) );
gives( 'ArrayRef',     'an overloaded operator gives what its sub does', overloading( '+', 'return [];', "my \$x = \$k + 5;\n$see" ) );
gives( 'ArrayRef|Inf|NaN|Num', '... or a number, for one that is no object', overloading( '+', 'return [];', "my \$n = \@ARGV ? \$k : 2;\nmy \$x = \$n + 5;\n$see" ) );
gives( 'Str',          'a conversion gives text',               overloading( '""', "return 'k';", "my \$x = \"\$k\";\n$see" ) );
gives( 'ArrayRef|Int', 'what such a sub writes',                overloading( '""', "\$main::n = [];\nreturn 'k';", "our \$n = 1;\nmy \$t = \"\$k\";\nmy \$x = \$n;\n$see" ) );

gives( 'Blessed[Ref]|Inf|NaN|Num', 'an operator on what is not seen may run a sub of its own', "my \$x = Unseen::value() + 1;\n$see" );
gives( 'Blessed[Ref]|Str', '... so may text of it',             "my \$n = Unseen::value();\nmy \$x = \"a\$n\";\n$see" );

gives( 'Boolean',      'whether a sub is there',               "my \$f; my \$x = defined &\$f;\n$see" );
gives( 'Scalar',       'a scalar is given one value of a file', "my \$n = do './no-such-file.pl'; my \@a = (\$n); my \$x = \$a[0];\n$see" );
gives( 'False|Undef',  'the condition of a last if, or nothing', "sub f (\$n) { if (\$n > 0) { } } my \$x = f(\$ARGV[0]);\n$see" );

# --- a method of a file handle: perl's own, by the names that IO::File has
my $either = "package K { sub new { bless [] } sub fileno { [] } sub other { [] } } my \$h = \@ARGV ? K->new : \\*STDERR;";
gives( 'GlobRef',      'a reference to a glob',                "my \$x = \\*STDERR;\n$see" );
gives( 'GlobRef|ScalarRef', '... to a variable that may hold one', "my \$h = 1; my \$x = \\\$h; \$h = *STDERR;\n$see" );
gives( 'Int|Undef',    'fileno of a handle',                   "my \$h = \\*STDERR; my \$x = \$h->fileno;\n$see" );
gives( 'Int|Undef',    '... by its name',                      "my \$x = STDERR->fileno;\n$see" );
gives( 'Int|Undef',    '... by its name in a variable',        "my \$h = 'STDERR'; my \$x = \$h->fileno;\n$see" );
gives( 'ArrayRef|Int|Undef', '... of that or an object',       "$either my \$x = \$h->fileno;\n$see" );
gives( 'ArrayRef',     'a method that no handle has',          "$either my \$x = \$h->other;\n$see" );
gives( 'Scalar',       'one that no table has a type of',      "my \$x = STDERR->autoflush(1);\n$see" );
gives( 'Str',          'what read fills',                      "open my \$h, '<', 'f'; my \$x = 1; \$h->read(\$x, 5);\n$see" );
gives( 'Int',          'what print is given',                  "my \$x = 1; STDERR->print(\$x);\n$see" );

# --- an element of what a list assignment to new variables gave, by a key that it gave
gives( 'Int',          'an element of a record\'s hash',        "my (\$h, \$k) = ({a => 1}, 'a'); my \$x = \$h->{\$k};\n$see" );
gives( 'Int|Undef',    '... by a key that is not known',        "my (\$h, \$k) = ({a => 1}, \$ARGV[0]); my \$x = \$h->{\$k};\n$see" );
gives( 'Int|Undef',    '... in a sub, from its arguments',      "sub f { my (\$h, \$k) = \@_; my \$x = \$h->{\$k};\n$see\nreturn } f({a => 1}, \$ARGV[0]);" );
gives( 'ArrayRef|HashRef|Str|Undef', '... that is another one each turn', "my %h = (a => 'x', b => 'x'); for my \$i (0, 1) { my (\$u, \$k) = (1, \$ARGV[\$i]); my \$x = \$h{\$k};\n$see\n\$h{a} = {}; \$h{\$k} = [] }" );

# --- ... that method's own result, where the program has one, and it is given what perl gives it
my $tied = "package T { sub TIESCALAR { bless [\$_[1]] } sub FETCH { [] } sub TIEARRAY { bless {} } sub SHIFT { {} } sub TIEHANDLE { bless [] } sub READLINE { [] } }\n";
gives( 'ArrayRef',     'a tied variable',                     "$tied tie my \$t, 'T'; my \$x = \$t;\n$see" );
gives( 'ArrayRef|Int', 'one that had a value',                  "$tied sub ties { tie \${ \$_[0] }, 'T'; return } my \$t = 1; ties(\\\$t); my \$x = \$t;\n$see" );
gives( 'Int',          'not one beside it',                     "$tied tie my \$t, 'T'; my \$u = 1; my \$x = \$u; print \$t;\n$see" );
gives( 'ArrayRef|HashRef|Undef', 'what is shifted off a tied array, by SHIFT or FETCH',   "$tied tie my \@a, 'T'; my \$x = shift \@a;\n$see" );
gives( 'ArrayRef|Str|Undef', 'a line of a tied handle, by READLINE', "use feature 'bareword_filehandles'; $tied tie *IN, 'T'; my \$x = <IN>;\n$see" );
gives( 'ArrayRef|Str', 'what tie is given, class first',        "package T { sub TIESCALAR { my \$x = \@ARGV ? \$_[1] : \$_[0];\n$see\nbless [] } sub FETCH { 1 } } tie my \$t, 'T', []; print \$t;" );
gives( 'Blessed[Ref[Array]]', 'the object that it gave',        "package T { sub TIESCALAR { bless [] } sub FETCH { my \$x = \$_[0];\n$see\n1 } } tie my \$t, 'T'; print \$t;" );
gives( 'Blessed[Ref[Hash]]|Undef', 'what tied gives',      "package T { sub TIEARRAY { bless {} } } tie my \@a, 'T'; my \$x = tied \@a;\n$see" );
gives( 'HashRef',      'what is printed to a tied handle',      "use feature 'bareword_filehandles'; package T { sub TIEHANDLE { bless [] } sub PRINT { my \$x = \$_[1];\n$see\n1 } } tie *IN, 'T'; print {*IN} {};" );
gives( 'HashRef|Str',  'what a warn handler is given',          "\$SIG{__WARN__} = sub (\$x) {\n$see\n}; warn {};" );
gives( 'Str',          '... one of a signal',                   "\$SIG{INT} = sub (\$x) {\n$see\n}; warn {};" );
gives( 'Scalar',       '... of what nobody knows',              "\$SIG{\$ARGV[0]} = sub (\$x) {\n$see\n}; warn {};" );
gives( 'Scalar',       '... of what dies',                      "\$SIG{__DIE__} = sub (\$x) {\n$see\n}; die {};" );

# --- a call of what may be any sub: all of the program is read, so it is one of the program's
my $kept = "my \@a = (1);";
gives( 'Int',          'leaves alone what no sub of it writes', "$kept sub one { return 1 } my \$g = \\&one; my \$m = \$ARGV[0]; my \$f = main->\$m; print \$g; \$f->(); my \$x = \$a[0];\n$see" );
gives( 'ArrayRef|Int|Undef', '... and not what one writes', "$kept sub w { \$a[0] = [] } my \$g = \\&w; my \$m = \$ARGV[0]; my \$f = main->\$m; print \$g; \$f->(); my \$x = \$a[0];\n$see" );
gives( 'Int',          'gives what those give that a reference is taken to', "sub h { return [] } sub one { return 1 } my \$g = \\&one; my \$m = \$ARGV[0]; my \$f = main->\$m; print \$g; my \$x = \$f->();\n$see" );
gives( 'ArrayRef|Int', '... of a named one as well',            "sub h { return [] } sub one { return 1 } my \$g = \\&one; my \$h = \\&h; print \$h; my \$m = \$ARGV[0]; my \$f = main->\$m; print \$g; my \$x = \$f->();\n$see" );
gives( 'ArrayRef|Int', 'and hands them what it is given',       "my \$g = sub (\$x) {\n$see\n}; my \$m = \$ARGV[0]; my \$f = main->\$m; print \$g; \$f->([]); \$g->(1);" );
gives( 'Scalar',       'an element of what may be anything is one value, whatever arrays there are',
    "sub g { return {} } sub f (\$o) {\nmy \@a = (1); my \$c = sub { push \@a, 2 };\nmy \$x = \$o->{k};\n$see\nreturn \$c }\nmy \$m = \$ARGV[0]; my \$o = main->\$m;\nf(\$o)->();" );
gives( 'Int',          'a method by a name that is not known',  "$two$kept my \$m = \$ARGV[0]; A->\$m; my \$x = \$a[0];\n$see" );
gives( 'ArrayRef',     '... is given what the call gives',      "package A { sub n (\$c, \$x) {\n$see\n} } my \$m = \$ARGV[0]; A->\$m([]);" );
gives( 'Scalar',       'one that can finds by such a name',     "package A { sub m (\$s) { return 1 } sub k (\$s) { return {} } } my \$f = A->can(\$ARGV[0]); my \$x = \$f->('A');\n$see" );

# --- the fields that a class's new sets
sub class ( $fields, $new, $method = 'x' ) { return "class P { $fields }\nmy \$x = $new->$method;\n$see" }
gives( 'Int',          'a field has what new is given',         class( 'field $x :param :reader', 'P->new(x => 1)' ) );
gives( 'ArrayRef|Int', 'by each call',                          "class P { field \$x :param :reader } P->new(x => []);\nmy \$x = P->new(x => 1)->x;\n$see" );
gives( 'ArrayRef',     'the last of two',                       class( 'field $x :param :reader', 'P->new(x => 1, x => [])' ) );
gives( 'Int',          'by another name',                       class( 'field $x :param(n) :reader', 'P->new(n => 1)' ) );
gives( 'Int',          'not its default, where it is given',    class( 'field $x :param :reader = []', 'P->new(x => 1)' ) );
gives( 'ArrayRef',     'its default, where it is not',          class( 'field $x :param :reader = []', 'P->new()' ) );
gives( 'ArrayRef|Int', 'either, where one call lacks it',       "class P { field \$x :param :reader = [] } P->new;\nmy \$x = P->new(x => 1)->x;\n$see" );
gives( 'Str',          'names that are not known',              class( 'field $x :param :reader = 1', 'P->new(%ENV)' ) );
gives( 'Int',          'one made of another',                   class( 'field $n :param; field $x :reader = $n', 'P->new(n => 1)' ) );
gives( 'Undef',        'one that nothing sets',                 class( 'field $x :reader', 'P->new' ) );
gives( 'Int|Undef',    'one read before it is set',             class( 'field $y :reader; ADJUST { $y = $self->x } field $x :reader = 1', 'P->new', 'y' ) );
gives( 'Int',          'an object above it',                    "class P { field \$x :param :reader } class Q :isa(P) { field \$z :param }\nmy \$x = Q->new(x => 1, z => [])->x;\n$see" );
gives( 'ArrayRef|Undef', 'what delete takes out',               "my \%h = (n => []); my \$x = delete \$h{n};\n$see" );

# --- code that is not seen: it may put anything where a reference leads, and call any sub
gives( 'Scalar',       'shifted off what it was given',         "my \@a = (1); Unseen::fill(\\\@a); my \$x = shift \@a;\n$see" );
gives( 'Scalar',       '... popped off',                        "my \@a = (1); Unseen::fill(\\\@a); my \$x = pop \@a;\n$see" );
gives( 'Scalar',       '... deleted',                           "my \%h = (n => 1); Unseen::fill(\\\%h); my \$x = delete \$h{n};\n$see" );
gives( 'Scalar',       'a parameter, where a text is run',      "sub f (\$x) {\n$see\n} f(1); eval \$ARGV[0];" );

# --- a rule that reads what another call is made on is run again when that grows, in whatever order they ran
{
    my $graphs = graphs( wire_of("use v5.42;\nopen my \$in, '<', \\'hello';\nmy \$x = 1;\n\$in->read(\$x, 5);\n$see\n") );
    my %got;
    for my $seed ( 1 .. 30 ) {
        my $s    = $seed;
        my $flow = Chalk::IR::Analysis::Flow->run( $graphs, pick => sub ($n) { $s = ( $s * 1103515245 + 12345 ) % 2147483648; int( $s / 65536 ) % $n } );
        $got{ $flow->joined( map { $_->@* } probed( $graphs, $flow )->{0}->@* )->text } = true;
    }
    is( join( ', ', sort keys %got ), 'Str', 'a method of a file handle may write what it is given' );
}

# --- a builtin that gives one value gives one, also where T1 does not know it
gives( 'Int|Undef',   'an address, or undef for what is no reference', "my \$x = builtin::refaddr(\$ARGV[0]);\n$see" );
gives( 'GlobRef|Str', 'the handle that was selected, by name or itself', "my \$x = select(STDERR);\n$see" );
gives( 'Scalar',      'what select waits for is a list',               "my (\$x) = select(undef, undef, undef, 0);\n$see" );

# --- a parameter that is only read as a number is one, whoever calls; the call converts what is none
my $number = 'Inf|NaN|Num';
my $n      = 'main::PROBE(0, $n);';
gives( $number, 'only read as a number',                    "sub area (\$w, \$h) { return \$w * \$h } my \$n = area(2, 3);\n$n" );
gives( $number, '... out of \@_',                           "sub area { my (\$w, \$h) = \@_; return \$w * \$h } my \$n = area('3.0', 4);\n$n" );
gives( $number, '... shifted off it',                       "sub twice { my \$w = shift; return 2 * \$w } my \$n = twice(3);\n$n" );
gives( $number, '... by a sub that it is handed to',        "sub area (\$w, \$h) { return \$w * \$h } sub square (\$w) { return area(\$w, \$w) } my \$n = square(3);\n$n" );
gives( $number, '... by the sub itself',                    "sub down (\$k) { return \$k > 0 ? down(\$k - 1) : \$k * 2 } my \$n = down(3);\n$n" );
gives( 'Int',   'one that is returned too is what it was',  "sub both (\$w) { my \$m = \$w + 1; return \$w } my \$n = both(3);\n$n" );
gives( 'Inf|Int|NaN', 'one that is written is',                   "sub up (\$w) { \$w++; return \$w * 1 } my \$n = up(3);\n$n" );
gives( 'Inf|Int', 'one that is converted by hand is',         "sub num (\$w) { return 0 + \$w } my \$n = num(3);\n$n" );
gives( 'Inf|Int', 'one that is read through \@_ is',          "sub two { return \$_[0] * 2 } my \$n = two(3);\n$n" );
gives( 'Inf|Int', 'one that a closure reads is',              "sub late (\$w) { return sub { \$w * 2 } } my \$n = late(3)->();\n$n" );

# --- a method called through a reference, its object in a list: that is the first value, and the others its arguments
my $method = "class P { field \$n :param; method j (\$o) {\nmain::PROBE(0, \$o); main::PROBE(1, \$self);\n return 1 } } sub two { return (P->new( n => 1 ), 2) } my \$m = \\&P::j;";
gives( 'Int',    'the argument after an object of an array',   "$method my \@a = (P->new( n => 1 ), 2); \$m->(\@a);" );
gives( 'Int',    '... of a list that a sub gives',             "$method \$m->(two());" );
gives( 'Str',    '... after an array of the object alone',     "$method my \@a = (P->new( n => 1 )); \$m->(\@a, 'x');" );
gives( 'Int',    '... after the object by itself',             "$method \$m->(P->new( n => 1 ), 2);" );
gives( 'Int',    'a list of that object and more, by position', "class P { field \$n :param; method j (\$o) { my \@l = (\$self, \$o);\nmain::PROBE(0, \$l[1]);\n return 1 } } sub two { return (P->new( n => 1 ), 2) } my \$m = \\&P::j; \$m->(two());" );

# --- a list among the values that a class's new is given by name: any name may have any of them
gives( 'Str|Undef', 'a field that a list may give', "class S { field \$a :param; field \$c :param = 'd'; method t {\nmain::PROBE(0, \$c);\n} } sub two { return (1, c => 2) } S->new( a => two() )->t;" );

# asked(SOURCE) -> what the calls convert: the sub's name, which argument, to what.
my sub asked ($source) {
    my $graphs = graphs( wire_of("use v5.42; no warnings; use feature 'class';\n$source\n") );
    return join ', ', sort map { $_->[0]->name . " $_->[1] $_->[2]" } Chalk::IR::Analysis::Flow->run( $graphs, numerals => false )->conversions->@*;
}
is( asked('sub area ($w, $h) { return $w * $h } area(2, "3.0");'),                       'main::area 1 Num', 'text for a number is converted, a number is not' );
is( asked('sub area ($w, $h) { return $w * $h } area($ARGV[0], undef);'),                'main::area 0 Num, main::area 1 Num', 'so is what may be undef' );
is( asked('sub hi ($w) { return "hi $w" . $w } hi(2); hi(undef);'),                        'main::hi 0 Str', 'and undef for text; a number is text, too' );
is( asked('sub f ($w) { return $w * 2 } f([]);'),                                        '', 'a reference is not: the sub converts it while it is there' );
is( asked('sub f ($w) { return $w * 2 } my @a = ("1"); f(@a);'),                         '', 'nor is what an array gives' );
is( asked('sub f ($w //= 1) { return $w * 2 } f("1");'),                                 '', 'nor what a default looks at' );
is( asked('sub f ($w) { return $w * 2 } sub g ($w) { return $w } my $c = @ARGV ? \&f : \&g; $c->("1");'), '', 'nor what another sub of the call takes as it is' );
is( asked('class K { method area ($w, $h) { return $w * $h } } K->new->area("2", 3);'),  'area 1 Num', 'a method is as a sub' );

# --- a sub that its package imports, or that is a constant, is found before a parent's
gives( 'Int', 'an imported sub is the class\'s own method', "package Low { sub fl { 3 } } package Top { sub fl { 'top' } } package Kid { BEGIN { our \@ISA = ('Top'); *fl = \\&Low::fl } } package main; my \$x = Kid->fl;\n$see" );
gives( 'Int', 'a constant too', "package Top { sub fl { 'top' } } package Kid { our \@ISA = ('Top'); use constant fl => 3 } package main; my \$x = Kid->fl;\n$see" );

# --- one inherited constructor makes the objects of two classes: each call's own has the class that it names
for my $case (
    [ 'Int',          'an object of the class named here',       'sub new { my $class = shift; return bless {}, $class }',                                'Kid->new->m' ],
    [ 'ArrayRef',     'and of the other there',                  'sub new { my $class = shift; return bless {}, $class }',                                'Top->new->m' ],
    [ 'Int',          'by a signature',                          'sub new ($class) { return bless [], $class }',                                         'Kid->new->m' ],
    [ 'ArrayRef|Int', 'of either, where the name may be either', 'sub new { my $class = shift; return bless {}, $class }',                                '(@ARGV ? "Kid" : "Top")->new->m' ],
    [ 'ArrayRef|Int', 'not where the sub may take another name', 'sub new { my $class = shift; $class = "Top" if @ARGV; return bless {}, $class }',        'Kid->new->m' ],
    [ 'ArrayRef|Int', 'nor the second argument',                 'sub new { shift; my $class = shift; return bless {}, $class }',                         'Kid->new("Top")->m' ],
    [ 'ArrayRef|Int', 'nor for one that it keeps',               'my $one; sub new { my $class = shift; return $one if $one; return $one = bless {}, $class }', 'Kid->new->m' ],
) {
    my ( $type, $name, $new, $call ) = $case->@*;
    gives( $type, $name, "package Top { $new sub m { [] } } package Kid { our \@ISA = ('Top'); sub m { 1 } } package main;\n"
            . "my \@all = ( Top->new('Kid'), Kid->new('Top') ); my \$x = $call;\n$see" );
}

done_testing;
