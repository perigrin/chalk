# ABOUTME: Guard (CLAUDE.md constraint 6): every module in lib/ is a `class` -- no `package`, no
# ABOUTME: bless, no @ISA or use parent. The modules not yet converted are listed; the list only shrinks.
use 5.42.0;
use lib 't/lib';
use Test::Chalk;
use File::Find;

# STILL TO CONVERT, each with what is left in it. A module here that no longer
# breaks the rule fails this test until it is taken off the list.
my %KNOWN = (
    'lib/Chalk/Bootstrap/Earley.pm'              => 'LeoThunk: an inner package, blessed',
    'lib/Chalk/IR/Analysis.pm'                   => 'a package of subs',
    'lib/Chalk/IR/Graph/TypedInvariant.pm'       => 'a package of subs',
    'lib/Chalk/IR/Node.pm'                       => 'package block for warnings::register',
    'lib/Chalk/IR/Serialize/JSON.pm'             => 'a package of subs',
    'lib/Chalk/Impl.pm'                          => 'a package of subs',
    'lib/Chalk/Impl/ENV.pm'                      => 'package + bless (11a5315f8 pattern)',
    'lib/Chalk/Impl/INC.pm'                      => 'package + bless (11a5315f8)',
    'lib/Chalk/Impl/INPUT_RECORD_SEPARATOR.pm'   => 'package + bless (11a5315f8 pattern)',
    'lib/Chalk/Impl/OS_ERROR.pm'                 => 'package + bless (11a5315f8 pattern)',
    'lib/Chalk/Impl/PROCESS_ID.pm'               => 'package + bless (11a5315f8 pattern)',
    'lib/Chalk/Impl/REAL_USER_ID.pm'             => 'package + bless (11a5315f8 pattern)',
    'lib/Chalk/Impl/SIG.pm'                      => 'package + bless (11a5315f8)',
    'lib/Chalk/Regex/Graph.pm'                   => 'package, blessed hash',
    'lib/Chalk/Regex/Parse.pm'                   => 'a package of subs',
    'lib/Chalk/Regex/Pattern.pm'                 => 'a package of subs',
    'lib/Chalk/Target/LLVM.pm'                   => 'package, use parent',
    'lib/Chalk/Target/LLVM/Builder.pm'           => 'Builder: one blessed hash over 8 files (to be one class)',
    'lib/Chalk/Target/LLVM/Builder/Args.pm'      => 'Builder (and its Args analyser)',
    'lib/Chalk/Target/LLVM/Builder/Calls.pm'     => 'Builder (and its Unread marker)',
    'lib/Chalk/Target/LLVM/Builder/Containers.pm'=> 'Builder',
    'lib/Chalk/Target/LLVM/Builder/Control.pm'   => 'Builder',
    'lib/Chalk/Target/LLVM/Builder/Regex.pm'     => 'Builder',
    'lib/Chalk/Target/LLVM/Builder/Values.pm'    => 'Builder',
    'lib/Chalk/Target/LLVM/Builder/Variables.pm' => 'Builder',
    'lib/Chalk/Target/LLVM/Lower.pm'             => 'blesses the Builder',
    'lib/Chalk/Target/LLVM/Printer.pm'           => 'a package of subs',
);

my @files;
find( sub { push @files, $File::Find::name if /\.pm\z/ }, 'lib' );

for my $file ( sort @files ) {
    open my $fh, '<:utf8', $file or die "$file: $!";
    my ( @bad, $class, $pod );
    while ( my $line = <$fh> ) {
        $pod = 1 if $line =~ /^=\w/;
        $pod = 0, next if $line =~ /^=cut/;
        next if $pod || $line =~ /^\s*#/;
        ( my $code = $line ) =~ s/"(?:[^"\\]|\\.)*"//g;    # a string is not code
        $code =~ s/'(?:[^'\\]|\\.)*'//g;
        $code =~ s/\s#.*//;
        $class = 1 if $code =~ /^\s*class\s+[A-Z]/;
        push @bad, "$.: $line" if $code =~ /^\s*package\s+[A-Z]/
            || $code =~ /\bbless\s*[\(\{\\\$]/
            || $code =~ /\buse\s+(?:parent|base)\b|\@ISA\s*=|push\s*\(?\s*\@ISA/;
    }
    push @bad, "no class\n" unless $class;
    if ( my $why = $KNOWN{$file} ) {
        ok( scalar @bad, "$file: still to convert ($why)" )
            or diag "$file is a class now: take it off the list";
    }
    else {
        ok( !@bad, "$file: a class, as constraint 6 asks" ) or diag @bad;
    }
}

done_testing;
