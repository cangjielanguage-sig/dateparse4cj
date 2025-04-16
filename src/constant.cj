package dateparse

import std.collection.HashMap

/**
 * DateState 枚举定义了日期解析过程中的所有可能状态
 * 这些状态用于在解析日期字符串时追踪当前的解析进度和上下文
 * 状态名称通常反映了已解析部分的特点和期望的下一个输入
 */
public enum DateState {
    | dateStart               // 解析的初始状态
	| dateDigit               // 遇到数字开头的日期格式
	| dateDigitSt             // 特定格式的数字日期
	| dateYearDash            // 年份后跟破折号，如 2006-
	| dateYearDashAlphaDash   // 年份-月份(字母)-，如 2006-Jan-
	| dateYearDashDash        // 年份后跟两个破折号，如 2006--
	| dateYearDashDashWs      // 年-月-日 后跟空格，如 2006-01-02 
	| dateYearDashDashT       // ISO8601 格式，如 2006-01-02T
	| dateYearDashDashOffset  // 年-月-日 后跟时区偏移，如 2006-01-02-07:00
	| dateDigitDash           // 数字后跟破折号
	| dateDigitDashAlpha      // 数字-字母，如 02-Jan
	| dateDigitDashAlphaDash  // 数字-字母-，如 02-Jan-
	| dateDigitDot            // 数字后跟点，如 02.
	| dateDigitDotDot         // 数字后跟两个点，如 02..
	| dateDigitSlash          // 数字后跟斜杠，如 02/
	| dateDigitYearSlash      // 年份后跟斜杠，如 2006/
	| dateDigitSlashAlpha     // 数字/字母，如 02/Jan
	| dateDigitColon          // 数字后跟冒号，通常用于时间部分
	| dateDigitChineseYear    // 中文年份格式，如 2006年
	| dateDigitChineseYearWs  // 中文年月日格式后跟空格，如 2006年01月02日 
	| dateDigitWs             // 数字后跟空格
	| dateDigitWsMoYear       // 数字 月份 年份，如 02 Jan 2006
	| dateDigitWsMolong       // 数字 完整月份名称，如 02 January
	| dateAlpha               // 字母开头的日期，如 January
	| dateAlphaWs             // 字母后跟空格，如 Jan 
	| dateAlphaWsDigit        // 字母 数字，如 Jan 02
	| dateAlphaWsDigitMore    // 字母 数字 后跟更多内容
	| dateAlphaWsDigitMoreWs  // 字母 数字 空格
	| dateAlphaWsDigitMoreWsYear // 字母 数字 空格 年份，如 Jan 02 2006
	| dateAlphaWsMonth        // 字母 空格 月份
	| dateAlphaWsDigitYearmaybe // 字母 空格 数字 可能是年份
	| dateAlphaWsMonthMore    // 字母 空格 月份 后跟更多内容
	| dateAlphaWsMonthSuffix  // 字母 空格 月份后缀，如 Jan 2nd
	| dateAlphaWsMore         // 字母 空格 后跟更多内容
	| dateAlphaWsAtTime       // 字母 空格 at 时间
	| dateAlphaWsAlpha        // 字母 空格 字母，如 Jan Feb
	| dateAlphaWsAlphaYearmaybe // 字母 空格 字母 可能是年份
	| dateAlphaPeriodWsDigit  // 字母.空格数字，如 Jan. 02
	| dateWeekdayComma        // 星期几后跟逗号，如 Monday,
	| dateWeekdayAbbrevComma  // 星期几缩写后跟逗号，如 Mon,

	public func toString(): String {
		return match (this) {
			case DateState.dateStart => "dateStart"
			case DateState.dateDigit => "dateDigit"
			case DateState.dateDigitSt => "dateDigitSt"
			case DateState.dateYearDash => "dateYearDash"
			case DateState.dateYearDashAlphaDash => "dateYearDashAlphaDash"
			case DateState.dateYearDashDash => "dateYearDashDash"
			case DateState.dateYearDashDashWs => "dateYearDashDashWs"
			case DateState.dateYearDashDashT => "dateYearDashDashT"
			case DateState.dateYearDashDashOffset => "dateYearDashDashOffset"
			case DateState.dateDigitDash => "dateDigitDash"
			case DateState.dateDigitDashAlpha => "dateDigitDashAlpha"
			case DateState.dateDigitDashAlphaDash => "dateDigitDashAlphaDash"
			case DateState.dateDigitDot => "dateDigitDot"
			case DateState.dateDigitDotDot => "dateDigitDotDot"
			case DateState.dateDigitSlash => "dateDigitSlash"
			case DateState.dateDigitYearSlash => "dateDigitYearSlash"
			case DateState.dateDigitSlashAlpha => "dateDigitSlashAlpha"
			case DateState.dateDigitColon => "dateDigitColon"
			case DateState.dateDigitChineseYear => "dateDigitChineseYear"
			case DateState.dateDigitChineseYearWs => "dateDigitChineseYearWs"
			case DateState.dateDigitWs => "dateDigitWs"
			case DateState.dateDigitWsMoYear => "dateDigitWsMoYear"
			case DateState.dateDigitWsMolong => "dateDigitWsMolong"
			case DateState.dateAlpha => "dateAlpha"
			case DateState.dateAlphaWs => "dateAlphaWs"
			case DateState.dateAlphaWsDigit => "dateAlphaWsDigit"
			case DateState.dateAlphaWsDigitMore => "dateAlphaWsDigitMore"
			case DateState.dateAlphaWsDigitMoreWs => "dateAlphaWsDigitMoreWs"
			case DateState.dateAlphaWsDigitMoreWsYear => "dateAlphaWsDigitMoreWsYear"
			case DateState.dateAlphaWsMonth => "dateAlphaWsMonth"
			case DateState.dateAlphaWsDigitYearmaybe => "dateAlphaWsDigitYearmaybe"
			case DateState.dateAlphaWsMonthMore => "dateAlphaWsMonthMore"
			case DateState.dateAlphaWsMonthSuffix => "dateAlphaWsMonthSuffix"
			case DateState.dateAlphaWsMore => "dateAlphaWsMore"
			case DateState.dateAlphaWsAtTime => "dateAlphaWsAtTime"
			case DateState.dateAlphaWsAlpha => "dateAlphaWsAlpha"
			case DateState.dateAlphaWsAlphaYearmaybe => "dateAlphaWsAlphaYearmaybe"
			case DateState.dateAlphaPeriodWsDigit => "dateAlphaPeriodWsDigit"
			case DateState.dateWeekdayComma => "dateWeekdayComma"
			case DateState.dateWeekdayAbbrevComma => "dateWeekdayAbbrevComma"
		}
	}
}

/**
 * TimeState 枚举定义了时间解析过程中的所有可能状态
 * 这些状态用于在解析时间部分时追踪当前的解析进度和上下文
 * 状态名称反映了当前时间解析的阶段和预期的下一个输入
 */
public enum TimeState{
    | timeIgnore              // 忽略时间部分
	| timeStart               // 时间解析的起始状态
	| timeWs                  // 时间后跟空格
	| timeWsAlpha             // 时间 空格 字母，可能是时区名称
	| timeWsAlphaWs           // 时间 空格 字母 空格
	| timeWsAlphaZoneOffset   // 时间 空格 字母 时区偏移，如 15:04 MST-0700
	| timeWsAlphaZoneOffsetWs // 时间 空格 字母 时区偏移 空格
	| timeWsAlphaZoneOffsetWsYear // 时间 空格 字母 时区偏移 空格 年份
	| timeWsAlphaZoneOffsetWsExtra // 时间 空格 字母 时区偏移 空格 额外内容
	| timeWsAMPMMaybe         // 时间 空格 可能是上/下午标记(AM/PM)
	| timeWsAMPM              // 时间 空格 确定是上/下午标记(AM/PM)
	| timeWsOffset            // 时间 空格 偏移量，如 15:04 -0700
	| timeWsOffsetWs          // 时间 空格 偏移量 空格
	| timeWsOffsetColonAlpha  // 时间 空格 偏移量带冒号 字母
	| timeWsOffsetColon       // 时间 空格 偏移量带冒号，如 15:04 -07:00
	| timeWsYear              // 时间 空格 年份
	| timeOffset              // 时间直接跟偏移量，如 15:04-0700
	| timeOffsetColon         // 时间直接跟带冒号的偏移量，如 15:04-07:00
	| timeAlpha               // 时间后跟字母
	| timePeriod              // 时间带小数点(毫秒)，如 15:04:05.999
	| timePeriodOffset        // 时间带小数点 偏移量，如 15:04:05.999-0700
	| timePeriodOffsetColon   // 时间带小数点 带冒号的偏移量，如 15:04:05.999-07:00
	| timePeriodOffsetColonWs // 时间带小数点 带冒号的偏移量 空格
	| timePeriodWs            // 时间带小数点 空格
	| timePeriodWsAlpha       // 时间带小数点 空格 字母
	| timePeriodWsOffset      // 时间带小数点 空格 偏移量
	| timePeriodWsOffsetWs    // 时间带小数点 空格 偏移量 空格
	| timePeriodWsOffsetWsAlpha // 时间带小数点 空格 偏移量 空格 字母
	| timePeriodWsOffsetColon // 时间带小数点 空格 带冒号的偏移量
	| timePeriodWsOffsetColonAlpha // 时间带小数点 空格 带冒号的偏移量 字母
	| timeZ                   // 时间后跟Z(UTC时区标记)，如 15:04:05Z
	| timeZDigit              // 时间后跟Z 数字

	public func toString(): String {
		return match (this) {
			case TimeState.timeIgnore => "timeIgnore"
			case TimeState.timeStart => "timeStart"
			case TimeState.timeWs => "timeWs"
			case TimeState.timeWsAlpha => "timeWsAlpha"
			case TimeState.timeWsAlphaWs => "timeWsAlphaWs"
			case TimeState.timeWsAlphaZoneOffset => "timeWsAlphaZoneOffset"
			case TimeState.timeWsAlphaZoneOffsetWs => "timeWsAlphaZoneOffsetWs"
			case TimeState.timeWsAlphaZoneOffsetWsYear => "timeWsAlphaZoneOffsetWsYear"
			case TimeState.timeWsAlphaZoneOffsetWsExtra => "timeWsAlphaZoneOffsetWsExtra"
			case TimeState.timeWsAMPMMaybe => "timeWsAMPMMaybe"
			case TimeState.timeWsAMPM => "timeWsAMPM"
			case TimeState.timeWsOffset => "timeWsOffset"
			case TimeState.timeWsOffsetWs => "timeWsOffsetWs"
			case TimeState.timeWsOffsetColonAlpha => "timeWsOffsetColonAlpha"
			case TimeState.timeWsOffsetColon => "timeWsOffsetColon"
			case TimeState.timeWsYear => "timeWsYear"
			case TimeState.timeOffset => "timeOffset"
			case TimeState.timeOffsetColon => "timeOffsetColon"
			case TimeState.timeAlpha => "timeAlpha"
			case TimeState.timePeriod => "timePeriod"
			case TimeState.timePeriodOffset => "timePeriodOffset"
			case TimeState.timePeriodOffsetColon => "timePeriodOffsetColon"
			case TimeState.timePeriodOffsetColonWs => "timePeriodOffsetColonWs"
			case TimeState.timePeriodWs => "timePeriodWs"
			case TimeState.timePeriodWsAlpha => "timePeriodWsAlpha"
			case TimeState.timePeriodWsOffset => "timePeriodWsOffset"
			case TimeState.timePeriodWsOffsetWs => "timePeriodWsOffsetWs"
			case TimeState.timePeriodWsOffsetWsAlpha => "timePeriodWsOffsetWsAlpha"
			case TimeState.timePeriodWsOffsetColon => "timePeriodWsOffsetColon"
			case TimeState.timePeriodWsOffsetColonAlpha => "timePeriodWsOffsetColonAlpha"
			case TimeState.timeZ => "timeZ"
			case TimeState.timeZDigit => "timeZDigit"
		}
	}

	operator func == (other: TimeState): Bool {
		return this.toString() == other.toString()
	}
}

/**
 * 包含星期几名称的混合列表，同时包含完整名称和缩写形式
 * 用于在日期字符串中识别星期几的表示
 * 包含小写形式以实现不区分大小写的匹配
 */
let days: Array<String> = [
    "mon",
    "tue",
    "wed",
    "thu",
    "fri",
    "sat",
    "sun",
    "monday",
    "tuesday",
    "wednesday",
    "thursday",
    "friday",
    "saturday",
    "sunday"
]

/**
 * 包含星期几完整名称的列表，用于准确匹配星期几
 * 包含小写和首字母大写两种形式，以支持不同格式的输入
 */
let daysFull: Array<String> = [
    "monday",
    "tuesday",
    "wednesday",
    "thursday",
    "friday",
    "saturday",
    "sunday",
	"Monday",
	"Tuesday",
	"Wednesday",
	"Thursday",
	"Friday",
	"Saturday",
	"Sunday"
]

/**
 * 星期几全称到缩写的映射表
 * 提供从完整名称到三字母缩写的快速转换
 * 同时支持小写和首字母大写两种形式
 */
let daysFullShort = HashMap<String, String>([
	("monday", "mon"),
	("tuesday", "tue"),
	("wednesday", "wed"),
	("thursday", "thu"),
	("friday", "fri"),
	("saturday", "sat"),
	("sunday", "sun"),
	("Monday", "Mon"),
	("Tuesday", "Tue"),
	("Wednesday", "Wed"),
	("Thursday", "Thu"),
	("Friday", "Fri"),
	("Saturday", "Sat"),
	("Sunday", "Sun")
])

/**
 * 月份名称列表，按照一年中的顺序排列
 * 用于在日期字符串中识别月份的英文表示
 * 所有月份名称均使用小写形式，便于不区分大小写的匹配
 */
let months: Array<String> = [
    "january",
    "february",
    "march",
    "april",
    "may",
    "june",
    "july",
    "august",
    "september",
    "october",
    "november",
    "december"
]

/**
 * 支持的时区缩写列表
 * 包含全球各地区时区的标准缩写和常用名称
 * 每个时区后注释了其对应的UTC偏移量
 * 此列表用于解析日期字符串中的时区信息
 */
let timeZones: Array<String> = [
    "WETDST", // 西欧光照利用时间（夏时制） +1:00
	"EETDST", // 东欧夏时制 +3:00
    "CETDST", // 中欧夏时制 +2:00
    "AESST",  // 澳大利亚东部夏时制 +11:00
	"METDST", // 中欧白昼时间 +2:00
    "NZDT",  // 新西兰夏令时 +13:00
    "IDLE",   // 国际日期变更线,东边 +12:00
    "NZST",   // 新西兰标准时间 +12:00
    "MEST",   // 中欧夏时制 +2:00
    "MEWT",   // 中欧冬时制 +1:00
	"AHST",   // 夏威仪-阿拉斯加标准时间 -10:00
    "CADT",   // 中澳大利亚夏时制 +10:30
    "SADT",   // 南澳大利亚夏时制 +10:30
    "IDLW",    // 国际日期变更线，西边 -12:00
    "CAST",   // 中澳大利亚标准时间 +9:30
    "LIGT",   // 澳大利亚墨尔本时间 +10:00
	"CEST",   // 中欧夏时制 +2:00
    "CST", // 中澳大利亚标准时间 +10:30
    "EST", // 东澳大利亚标准时间 +10:00
    "GST",    // 关岛标准时间 +10:00
    "SAT", // 南澳大利亚标准时间 +9:30
    "WDT", // 澳大利亚西部标准夏令时 +9:00
    "JST",    // 日本标准时间，(USSR Zone 8） +9:00
    "KST",    // 韩国标准时间 +9:00
    "WST", // 澳大利亚西部标准时间 +8:00
    "CCT",    // 中国沿海时间(北京时间) +8:00
    "NZT",    // 新西兰时间 +12:00
    "EET",    // 东欧，(USSR Zone 1） +2:00
    "FWT",    // 法国冬时制 +2:00
    "IST",    // 以色列标准时间 +2:00
    "SST",    // 瑞典夏时制 +2:00
    "BST",    // 英国夏时制 +1:00
    "CET",    // 中欧时间 +1:00
    "DNT",    // Dansk Normal Tid +1:00
    "FST",    // 法国夏时制 +1:00
    "MET",    // 中欧时间 +1:00
    "MEZ",    // 中欧时区 +1:00
    "NOR",    // 挪威标准时间 +1:00
    "SET",    // Seychelles Time +1:00
    "SWT",    // 瑞典冬时制 +1:00
    "GMT",    // 格林威治标准时间 0:00
    "WET",    // 西欧 0:00
    "WAT",    // 西非时间 -1:00
    "NDT",    // 纽芬兰（新大陆）白昼时间 -2:30
    "ADT",    // 大西洋白昼时间 -03:00
    "NFT",    // 纽芬兰（新大陆）标准时间 -3:30
    "NST",    // 纽芬兰（新大陆）标准时间 -3:30
    "AST",    // 大西洋标准时间（加拿大） -4:00
    "EDT",    // （美国)东部夏令时 -4:00
    "CDT",    // （美国)中部夏令时 -5:00
    "EST",    // （美国)东部标准时间 -5:00
    "CST",    // （美国)中部标准时间 -6:00
    "MDT",    // （美国)山地夏令时 -6:00
    "MST",    // （美国)山地标准时间 -7:00
    "PDT",    // （美国)太平洋夏令时 -7:00
    "PST",    // （美国)太平洋标准时间 -8:00
    "YDT",    // Yukon夏令时 -8:00
    "HDT",    // 夏威仪/阿拉斯加白昼时间 -9:00
    "YST",    // Yukon标准时 -9:00
    "UTC",     // 协调世界时 0:00
    "CAT",    // 中阿拉斯加时间 -10:00
	"MSK",    // 莫斯科时间 +3:00
	"JT",     // 爪哇时间 +7:30
    "IT",     // 伊朗时间 +3:30
    "BT",     // 巴格达时间 +3:00
    "NT"     // 州时间（Nome Time） -11:00
]

/**
 * 时区缩写到UTC偏移量的映射表
 * 提供从时区名称到标准偏移量字符串的快速查询
 * 键为时区缩写，值为格式化的偏移量字符串（如"+8:00"、"-5:00"）
 * 用于将识别到的时区名称转换为实际的时间偏移量
 */
let timeZoneOffset = HashMap<String, String>([
	("MSK" , "+3:00"),
	("CEST" , "+2:00"),
    ("NZDT" , "+13:00"),
    ("IDLE" , "+12:00"),
    ("NZST" , "+12:00"),
    ("NZT" , "+12:00"),
    ("AESST" , "+11:00"),
    ("CST" , "+10:30"),
    ("CADT" , "+10:30"),
    ("SADT" , "+10:30"),
    ("EST" , "+10:00"),
    ("GST" , "+10:00"),
    ("LIGT" , "+10:00"),
    ("CAST" , "+9:30"),
    ("SAT" , "+9:30"),
    ("WDT" , "+9:00"),
    ("JST" , "+9:00"),
    ("KST" , "+9:00"),	
    ("WST" , "+8:00"),
    ("CCT" , "+8:00"),
    ("JT" , "+7:30"),
    ("IT" , "+3:30"),
    ("BT" , "+3:00"),
    ("EETDST" , "+3:00"),
    ("CETDST" , "+2:00"),
    ("EET" , "+2:00"),
    ("FWT" , "+2:00"),
    ("IST" , "+2:00"),
    ("MEST" , "+2:00"),
    ("METDST" , "+2:00"),	
    ("SST" , "+2:00"),
    ("BST" , "+1:00"),
    ("CET" , "+1:00"),
    ("DNT" , "+1:00"),
    ("FST" , "+1:00"),
    ("MET" , "+1:00"),
    ("MEWT" , "+1:00"),
    ("MEZ" , "+1:00"),
    ("NOR" , "+1:00"),
    ("SET" , "+1:00"),
    ("SWT" , "+1:00"),
    ("WETDST" , "+1:00"),
    ("GMT" , "0:00"),	
    ("WET" , "0:00"),
    ("WAT" , "-1:00"),
    ("NDT" , "-2:30"),
    ("ADT" , "-03:00"),
    ("NFT" , "-3:30"),
    ("NST" , "-3:30"),
    ("AST" , "-4:00"),
    ("EDT" , "-4:00"),
    ("CDT" , "-5:00"),
    ("EST" , "-5:00"),
    ("CST" , "-6:00"),
    ("MDT" , "-6:00"),
    ("MST" , "-7:00"),	
    ("PDT" , "-7:00"),
    ("PST" , "-8:00"),
    ("YDT" , "-8:00"),
    ("HDT" , "-9:00"),
    ("YST" , "-9:00"),
    ("AHST" , "-10:00"),
    ("CAT" , "-10:00"),
    ("NT" , "-11:00"),
    ("IDLW" , "-12:00"),
    ("UTC" , "0:00")
])
