package twins.access;

/** Several types that have functions of the same names. */
class Several {
	public static function said(s:String):String {
		return 'several';
	}

	public static function only(s:String):String {
		return 'several';
	}

	public static function counted(n:Int):String {
		return 'several';
	}
}

class Second {
	public static function said(s:String):String {
		return 'second';
	}

	public static function counted(n:Int):String {
		return 'second';
	}

	public static function shown(s:String):String {
		return 'second';
	}
}

private class Hidden {
	public static function said(s:String):String {
		return 'hidden';
	}

	public static function shown(s:String):String {
		return 'hidden';
	}
}

class Another {
	public static function said(s:String):String {
		return 'another';
	}

	public static function shown(s:String):String {
		return 'another';
	}
}

class Fourth {
	public static function said(n:Int):String {
		return 'fourth';
	}

	public static function counted(n:Int):String {
		return 'fourth';
	}
}

class Fifth {
	public static function said(s:String):String {
		return 'fifth';
	}
}

class Behind {
	public static function told(s:String):String {
		return 'behind';
	}
}
