implement Indent;

#
# test/indent.b - gg=G must leave this as it is: the indenting the
# Inferno and InferNode trees use.
#

include "sys.m";
	sys: Sys;
	sprint: import sys;
include "draw.m";

Indent: module
{
	init:	fn(nil: ref Draw->Context, args: list of string);
};

Ok, Bad,
Gone: con iota;

names := array[] of {
	Ok =>	"ok",
	Bad =>	"bad",
	Gone =>	"gone",
};

T: adt {
	n:	int;
	pick {
	Leaf =>
		v:	string;
	Node =>
		l, r:	ref T;
	}
	sum:	fn(t: self ref T): int;
};

init(nil: ref Draw->Context, args: list of string)
{
	sys = load Sys Sys->PATH;
	for(a := args; a != nil; a = tl a)
		if(hd a == "-v")
			sys->print("verbose\n");
		else
			sys->print("%s\n", hd a);
	n := len args;
	if(n > 1 &&
	   hd args != "-")
		n--;
	s := "a" ::
		"b" :: nil;
	x := sprint("%d %d",
		n, len s);
	sys->print("%s\n", x);
Loop:
	for(;;) alt {
	m := <-c =>
		if(m == nil)
			break Loop;
	* =>
		;
	}
	case n {
	0 or
	1 =>
		sys->print("few\n");
	# the rest
	* =>
		{
			sys->print("many\n");
		} exception e {
		"fail:*" =>
			raise e;
		}
	}
	f(
		n
	);
}

c: chan of string;

f(n: int)
{
	while(n > 0){
		if(n % 2){	# odd
			n--;
			continue;
		} else
			n /= 2;
	}
}

T.sum(t: self ref T): int
{
	pick u := t {
	Leaf =>
		return 1;
	Node =>
		return u.l.sum() + u.r.sum();
	}
	return 0;
}
