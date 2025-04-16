#### class DateParse

```cangjie
/** 获取 DateParse 的默认实例
 *
 * @return DateParse 的单例实例
 */
public static prop default: DateParse
```

```cangjie
/** 解析任意格式的日期字符串
 * 自动检测字符串格式并转换为 DateTime 对象
 *
 * @param dateStr 要解析的日期字符串
 * @param loc 可选的时区信息，如果不提供则使用本地时区
 * @param opts 可选的解析选项
 * @return 解析后的 DateTime 对象
 */
public func parseAny(dateStr: String, loc: ?TimeZone, opts: ?Array<ParserOption>): DateTime
```

```cangjie
/** 在指定时区解析日期字符串
 * 自动检测字符串格式并转换为指定时区的 DateTime 对象
 *
 * @param dateStr 要解析的日期字符串
 * @param loc 目标时区
 * @param opts 可选的解析选项
 * @return 解析后的 DateTime 对象
 */
public func parseIn(dateStr: String, loc: TimeZone, opts: ?Array<ParserOption>): DateTime
```

```cangjie
/** 在本地时区解析日期字符串
 * 自动检测字符串格式并转换为本地时区的 DateTime 对象
 *
 * @param dateStr 要解析的日期字符串
 * @param opts 可选的解析选项
 * @return 解析后的 DateTime 对象
 */
public func parseLocal(dateStr: String, opts: ?Array<ParserOption>): DateTime
```

```cangjie
/** 解析日期字符串，错误时抛出异常
 * 如果解析失败则会抛出异常而不是返回错误
 *
 * @param dateStr 要解析的日期字符串
 * @param loc 可选的时区信息，如果不提供则使用 UTC 时区
 * @param opts 可选的解析选项
 * @return 解析后的 DateTime 对象
 * @throws Exception 如果无法解析日期字符串
 */
public func mustParse(dateStr: String, loc: ?TimeZone, opts: ?Array<ParserOption>): DateTime
```

```cangjie
/** 获取日期字符串的格式模板
 * 解析日期并返回其格式字符串，而不是 DateTime 对象
 *
 * @param dateStr 要解析的日期字符串
 * @param loc 可选的时区信息，如果不提供则使用本地时区
 * @param opts 可选的解析选项
 * @return 日期字符串的格式
 */
public func parseFormat(dateStr: String, loc: ?TimeZone, opts: ?Array<ParserOption>): String
```

```cangjie
/** 获取处理后的日期字符串
 * 解析日期并返回字符串，而不是 DateTime 对象
 *
 * @param dateStr 要解析的日期字符串
 * @param loc 可选的时区信息，如果不提供则使用本地时区
 * @param opts 可选的解析选项
 * @return 处理后的日期字符串
 */
public func parseDateStr(dateStr: String, loc: ?TimeZone, opts: ?Array<ParserOption>): String
```

```cangjie
/** 获取处理后的日期字符串和格式模板
 * 解析日期并返回字符串和格式，而不是 DateTime 对象
 *
 * @param dateStr 要解析的日期字符串
 * @param loc 可选的时区信息，如果不提供则使用本地时区
 * @param opts 可选的解析选项
 * @return 包含处理后的日期字符串和格式的数组
 */
public func parseStrAndFormat(dateStr: String, loc: ?TimeZone, opts: ?Array<ParserOption>): Array<String>
```

```cangjie
/** 严格解析日期字符串
 * 如果日期格式存在歧义（如月/日顺序不确定）则抛出异常
 *
 * @param dateStr 要解析的日期字符串
 * @param loc 可选的时区信息，如果不提供则使用本地时区
 * @param opts 可选的解析选项
 * @return 解析后的 DateTime 对象
 * @throws ExceptionAmbiguous 如果日期格式存在歧义
 */
public func parseStrict(dateStr: String, loc: ?TimeZone, opts: ?Array<ParserOption>): DateTime
```

```cangjie
/** 解析日期时间字符串的核心方法
 * 该方法包含复杂的状态机逻辑，处理各种格式的日期时间字符串
 *
 * 支持的日期格式包括:
 * - RFC3339     "2006-01-02T15:04:05Z07:00"
 * - RFC822      "02 Jan 06 15:04 MST"
 * - ANSIC       "Mon Jan _2 15:04:05 2006"
 * - UnixDate    "Mon Jan _2 15:04:05 MST 2006"
 * - RubyDate    "Mon Jan 02 15:04:05 -0700 2006"
 * - RFC850      "Monday, 02-Jan-06 15:04:05 MST"
 * - RFC1123     "Mon, 02 Jan 2006 15:04:05 MST"
 * - RFC1123Z    "Mon, 02 Jan 2006 15:04:05 -0700"
 * - RFC3339Nano "2006-01-02T15:04:05.999999999Z07:00"
 * - Unix 时间戳  "1136239445"
 *
 * @param dateStr 要解析的日期字符串
 * @param loc 时区信息
 * @param opts 可选的解析选项
 * @return 配置好的 Parser 对象
 * @throws ExceptionUnknown 如果无法识别日期格式
 */
public func parseTime(dateStr: String, loc: TimeZone, opts: ?Array<ParserOption>): Parser
```

#### class Parser

```cangjie
/** 创建新的解析器实例
 *
 * @param dateStr 要解析的日期字符串
 * @param loc 时区信息
 * @param opts 可选的解析选项数组
 * @return 新创建的 Parser 实例
 */
public static func newParser(dateStr: String, loc: TimeZone, opts: ?Array<ParserOption>): Parser
```

```cangjie
/** 执行日期解析
 * 根据配置和解析状态将字符串解析为 DateTime 对象
 *
 * @return 解析后的 DateTime 对象
 * @throws Exception 如果解析失败
 */
public func parse(): DateTime
```

```cangjie
/** 设置日期解析状态
 *
 * @param state 新的日期状态
 */
public func setStateDate(state: DateState): Unit
```

```cangjie
/** 设置时间解析状态
 *
 * @param state 新的时间状态
 */
public func setStateTime(state: TimeState): Unit
```

```cangjie
/** 设置是否优先将第一个数字解析为月份
 *
 * @param preferMonthFirst 如果为 true，则优先将第一个数字解析为月份
 */
public func setPreferMonthFirst(preferMonthFirst: Bool): Unit
```

```cangjie
/** 设置是否在解析歧义时尝试交换月日
 *
 * @param retryAmbiguousDateWithSwap 如果为 true，则在月份超出范围时尝试交换日期和月份
 */
public func setRetryAmbiguousDateWithSwap(retryAmbiguousDateWithSwap: Bool): Unit
```

#### interface ParserOption

```cangjie
/** 将选项应用到解析器上
 *
 * @param parser 要配置的解析器实例
 */
func apply(parser: Parser): Unit
```

#### class ParserOptions

```cangjie
/** 创建设置是否优先将第一个数字解析为月份的选项
 *
 * @param preferMonthFirst 如果为 true，则优先将第一个数字解析为月份；否则优先解析为日期
 * @return 配置月份优先的解析选项
 */
public static func preferMonthFirst(preferMonthFirst: Bool): ParserOption
```

```cangjie
/** 创建设置是否在月份解析出错时尝试交换日期和月份的选项
 *
 * @param retryAmbiguousDateWithSwap 如果为 true，则在月份超出范围时尝试交换日期和月份
 * @return 配置交换重试的解析选项
 */
public static func retryAmbiguousDateWithSwap(retryAmbiguousDateWithSwap: Bool): ParserOption
```

#### enum DateState

```cangjie
/** 日期解析过程中的状态枚举
 * 表示解析器在处理日期部分时的当前状态
 *
 * | dateStart               // 解析的初始状态
 * | dateDigit               // 遇到数字开头的日期格式
 * | dateDigitSt             // 特定格式的数字日期
 * | dateYearDash            // 年份后跟破折号，如 2006-
 * | dateYearDashAlphaDash   // 年份-月份(字母)-，如 2006-Jan-
 * | dateYearDashDash        // 年份后跟两个破折号，如 2006--
 * | dateYearDashDashWs      // 年-月-日 后跟空格，如 2006-01-02 
 * | dateYearDashDashT       // ISO8601 格式，如 2006-01-02T
 * | dateYearDashDashOffset  // 年-月-日 后跟时区偏移，如 2006-01-02-07:00
 * | dateDigitDash           // 数字后跟破折号
 * | dateDigitDashAlpha      // 数字-字母，如 02-Jan
 * | dateDigitDashAlphaDash  // 数字-字母-，如 02-Jan-
 * | dateDigitDot            // 数字后跟点，如 02.
 * | dateDigitDotDot         // 数字后跟两个点，如 02..
 * | dateDigitSlash          // 数字后跟斜杠，如 02/
 * | dateDigitYearSlash      // 年份后跟斜杠，如 2006/
 * | dateDigitSlashAlpha     // 数字/字母，如 02/Jan
 * | dateDigitColon          // 数字后跟冒号，通常用于时间部分
 * | dateDigitChineseYear    // 中文年份格式，如 2006年
 * | dateDigitChineseYearWs  // 中文年月日格式后跟空格，如 2006年01月02日 
 * | dateDigitWs             // 数字后跟空格
 * | dateDigitWsMoYear       // 数字 月份 年份，如 02 Jan 2006
 * | dateDigitWsMolong       // 数字 完整月份名称，如 02 January
 * | dateAlpha               // 字母开头的日期，如 January
 * | dateAlphaWs             // 字母后跟空格，如 Jan 
 * | dateAlphaWsDigit        // 字母 数字，如 Jan 02
 * | dateAlphaWsDigitMore    // 字母 数字 后跟更多内容
 * | dateAlphaWsDigitMoreWs  // 字母 数字 空格
 * | dateAlphaWsDigitMoreWsYear // 字母 数字 空格 年份，如 Jan 02 2006
 * | dateAlphaWsMonth        // 字母 空格 月份
 * | dateAlphaWsDigitYearmaybe // 字母 空格 数字 可能是年份
 * | dateAlphaWsMonthMore    // 字母 空格 月份 后跟更多内容
 * | dateAlphaWsMonthSuffix  // 字母 空格 月份后缀，如 Jan 2nd
 * | dateAlphaWsMore         // 字母 空格 后跟更多内容
 * | dateAlphaWsAtTime       // 字母 空格 at 时间
 * | dateAlphaWsAlpha        // 字母 空格 字母，如 Jan Feb
 * | dateAlphaWsAlphaYearmaybe // 字母 空格 字母 可能是年份
 * | dateAlphaPeriodWsDigit  // 字母.空格数字，如 Jan. 02
 * | dateWeekdayComma        // 星期几后跟逗号，如 Monday,
 * | dateWeekdayAbbrevComma  // 星期几缩写后跟逗号，如 Mon,
 */
public enum DateState
```

```cangjie
/** 获取状态的字符串表示
 *
 * @return 状态名称字符串
 */
public func toString(): String
```

#### enum TimeState

```cangjie
/** 时间解析过程中的状态枚举
 * 表示解析器在处理时间部分时的当前状态
 *
 * | timeIgnore              // 忽略时间部分
 * | timeStart               // 时间解析的起始状态
 * | timeWs                  // 时间后跟空格
 * | timeWsAlpha             // 时间 空格 字母，可能是时区名称
 * | timeWsAlphaWs           // 时间 空格 字母 空格
 * | timeWsAlphaZoneOffset   // 时间 空格 字母 时区偏移，如 15:04 MST-0700
 * | timeWsAlphaZoneOffsetWs // 时间 空格 字母 时区偏移 空格
 * | timeWsAlphaZoneOffsetWsYear // 时间 空格 字母 时区偏移 空格 年份
 * | timeWsAlphaZoneOffsetWsExtra // 时间 空格 字母 时区偏移 空格 额外内容
 * | timeWsAMPMMaybe         // 时间 空格 可能是上/下午标记(AM/PM)
 * | timeWsAMPM              // 时间 空格 确定是上/下午标记(AM/PM)
 * | timeWsOffset            // 时间 空格 偏移量，如 15:04 -0700
 * | timeWsOffsetWs          // 时间 空格 偏移量 空格
 * | timeWsOffsetColonAlpha  // 时间 空格 偏移量带冒号 字母
 * | timeWsOffsetColon       // 时间 空格 偏移量带冒号，如 15:04 -07:00
 * | timeWsYear              // 时间 空格 年份
 * | timeOffset              // 时间直接跟偏移量，如 15:04-0700
 * | timeOffsetColon         // 时间直接跟带冒号的偏移量，如 15:04-07:00
 * | timeAlpha               // 时间后跟字母
 * | timePeriod              // 时间带小数点(毫秒)，如 15:04:05.999
 * | timePeriodOffset        // 时间带小数点 偏移量，如 15:04:05.999-0700
 * | timePeriodOffsetColon   // 时间带小数点 带冒号的偏移量，如 15:04:05.999-07:00
 * | timePeriodOffsetColonWs // 时间带小数点 带冒号的偏移量 空格
 * | timePeriodWs            // 时间带小数点 空格
 * | timePeriodWsAlpha       // 时间带小数点 空格 字母
 * | timePeriodWsOffset      // 时间带小数点 空格 偏移量
 * | timePeriodWsOffsetWs    // 时间带小数点 空格 偏移量 空格
 * | timePeriodWsOffsetWsAlpha // 时间带小数点 空格 偏移量 空格 字母
 * | timePeriodWsOffsetColon // 时间带小数点 空格 带冒号的偏移量
 * | timePeriodWsOffsetColonAlpha // 时间带小数点 空格 带冒号的偏移量 字母
 * | timeZ                   // 时间后跟Z(UTC时区标记)，如 15:04:05Z
 * | timeZDigit              // 时间后跟Z 数字
 */
public enum TimeState
```

```cangjie
/** 获取状态的字符串表示
 *
 * @return 状态名称字符串
 */
public func toString(): String
```

```cangjie
/** 比较两个时间状态是否相等
 *
 * @param other 要比较的另一个时间状态
 * @return 如果两个状态相等则返回 true，否则返回 false
 */
public operator func ==(other: TimeState): Bool
```

#### class ExceptionAmbiguous

```cangjie
/** 创建表示日期格式歧义的异常
 * 当日期字符串格式存在歧义（如月/日顺序不确定）时抛出
 */
public init()
```

```cangjie
/** 获取异常的错误消息
 *
 * @return 描述日期歧义的错误消息
 */
public prop message: String
```

#### class ExceptionUnknown

```cangjie
/** 创建表示无法识别日期格式的异常
 * 当日期字符串格式无法识别时抛出
 *
 * @param dateStr 无法解析的日期字符串
 */
public init(dateStr: String)
```

```cangjie
/** 获取异常的错误消息
 *
 * @return 描述无法识别的日期格式的错误消息
 */
public prop message: String
```
