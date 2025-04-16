# dateparse库设计介绍

## 描述
dateparse是一个用Cangjie语言实现的日期解析和格式化库，支持多种日期格式的解析、格式化及时间计算操作，具备灵活的格式定义、时区处理、本地化显示等高级功能，适用于需要高效日期时间处理的应用场景。

## class DateParse design API

### 类描述

DateParse是主要入口类，提供了各种解析日期时间字符串的方法，支持多种格式和时区处理。

### 类API

```cangjie
// class API
public class DateParse {
    public static prop default: DateParse
    public func parseAny(dateStr: String, loc: ?TimeZone, opts: ?Array<ParserOption>): DateTime
    public func parseIn(dateStr: String, loc: TimeZone, opts: ?Array<ParserOption>): DateTime
    public func parseLocal(dateStr: String, opts: ?Array<ParserOption>): DateTime
    public func mustParse(dateStr: String, loc: ?TimeZone, opts: ?Array<ParserOption>): DateTime
    public func parseFormat(dateStr: String, loc: ?TimeZone, opts: ?Array<ParserOption>): String
    public func parseDateStr(dateStr: String, loc: ?TimeZone, opts: ?Array<ParserOption>): String
    public func parseStrAndFormat(dateStr: String, loc: ?TimeZone, opts: ?Array<ParserOption>): Array<String>
    public func parseStrict(dateStr: String, loc: ?TimeZone, opts: ?Array<ParserOption>): DateTime
    public func parseTime(dateStr: String, loc: TimeZone, opts: ?Array<ParserOption>): Parser
}
```

## class Parser design API

### 类描述

Parser是核心解析类，负责处理日期时间字符串的具体解析逻辑，管理解析状态和解析结果。

### 类API

```cangjie
// class API
public class Parser {
    public static func newParser(dateStr: String, loc: TimeZone, opts: ?Array<ParserOption>): Parser
    public func getLoc(): ?TimeZone
    public func getPreferMonthFirst(): Bool
    public func getRetryAmbiguousDateWithSwap(): Bool
    public func getAmbiguousMD(): Bool
    public func getStateDate(): DateState
    public func getStateTime(): TimeState
    public func getFormat(): Array<Rune>
    public func getDateStr(): String
    public func getFullMonth(): String
    public func parse(): DateTime
    public func setStateDate(state: DateState): Unit
    public func setStateTime(state: TimeState): Unit
    public func setPreferMonthFirst(preferMonthFirst: Bool): Unit
    public func setRetryAmbiguousDateWithSwap(retryAmbiguousDateWithSwap: Bool): Unit
}
```

## interface ParserOption design API

### 类描述

ParserOption是配置Parser行为的接口，所有解析选项必须实现此接口。

### 类API

```cangjie
// interface API
public interface ParserOption {
    func apply(parser: Parser): Unit
}
```

## class ParserOptions design API

### 类描述

ParserOptions提供创建各种解析选项的静态工厂方法。

### 类API

```cangjie
// class API
public class ParserOptions {
    public static func preferMonthFirst(preferMonthFirst: Bool): ParserOption
    public static func retryAmbiguousDateWithSwap(retryAmbiguousDateWithSwap: Bool): ParserOption
}
```

## enum DateState design API

### 类描述

DateState枚举定义了日期解析过程中的所有可能状态，用于跟踪解析进度。

### 类API

```cangjie
// enum API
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
	| dateWeekdayAbbrevComma  // 星期几缩写后跟逗号，如 Mon

    public func toString(): String
}
```

## enum TimeState design API

### 类描述

TimeState枚举定义了时间解析过程中的所有可能状态，用于跟踪时间部分的解析进度。

### 类API

```cangjie
// enum API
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

    public func toString(): String
    public operator func ==(other: TimeState): Bool
}
```

## 架构图

### 依赖关系

- **`DateParse`**
  - **功能**：作为库的主要入口点，提供各种日期解析方法
  - **作用**：封装解析逻辑，为用户提供简单直观的API

- **`Parser`**
  - **功能**：实现具体的日期时间解析逻辑，管理解析状态和过程
  - **作用**：作为解析引擎，处理各种复杂的日期格式和边缘情况

- **`ParserOption` 接口和 `ParserOptions` 类**
  - **功能**：定义和创建解析选项，用于配置解析器行为
  - **作用**：提供灵活的解析配置能力，处理日期歧义等问题

- **`DateState` 和 `TimeState` 枚举**
  - **功能**：定义解析过程中的所有可能状态
  - **作用**：实现状态机逻辑，跟踪解析进度，决定下一步操作

- **异常类**
  - **功能**：提供专门的异常类型，如 `ExceptionAmbiguous` 和 `ExceptionUnknown`
  - **作用**：精确报告解析错误，提供有用的错误信息

### 架构图设计描述

- **`DateParse`** 是对外的统一入口，提供多种日期解析方法，封装内部复杂逻辑
  
- **`Parser`** 包含复杂的状态机实现，能够处理多种日期格式
  - 使用 `DateState` 和 `TimeState` 枚举来追踪解析状态
  - 维护多个索引和长度变量，记录日期各部分在字符串中的位置
  - 支持通过 `ParserOption` 接口自定义解析行为

- **解析流程**：
  1. 用户调用 `DateParse` 类的方法
  2. 创建 `Parser` 实例并应用选项
  3. 执行状态机驱动的解析过程
  4. 返回解析结果或抛出适当的异常

- **可扩展性**：
  - 通过 `ParserOption` 接口可以轻松添加新的解析选项
  - 枚举状态可以扩展以支持新的日期格式
  - 模块化设计使得添加新功能不会影响现有代码

## 展示示例

### 示例1：解析多种格式日期功能示例

功能示例描述: 这个示例展示了如何解析各种不同格式的日期字符串，而无需指定具体格式。

示例代码如下：

```cangjie
import dateparse.*
import std.collection.HashMap
import std.time.DateTime

main() {
	// 实例时间格式
	let mainInputs = HashMap<String, String>([
        // 标准日期时间格式
        ("May 8, 2009 5:57:51 PM","2009-05-08T17:57:51+08:00"),

        // 简单月日年格式
        ("oct 7, 1970","1970-10-07T00:00:00+08:00"),
        ("oct 7, '70","1970-10-07T00:00:00+08:00"),
        ("oct. 7, 1970","1970-10-07T00:00:00+08:00"),
        ("oct. 7, 70","1970-10-07T00:00:00+08:00"),

        // Go的标准时间格式
        ("Mon Jan  2 15:04:05 2006","2006-01-02T15:04:05+08:00"),
        ("Mon Jan  2 15:04:05 MST 2006","2006-01-02T15:04:05-07:00"),
        ("Mon Jan 02 15:04:05 -0700 2006","2006-01-02T15:04:05-07:00"),
        ("Monday, 02-Jan-06 15:04:05 MST","2006-01-02T15:04:05-07:00"),
        ("Mon, 02 Jan 2006 15:04:05 MST","2006-01-02T15:04:05-07:00"),

        // 带时区的日期时间格式
        ("Tue, 11 Jul 2017 16:28:13 +0200 CEST","2017-07-11T16:28:13+04:00"),
        ("Mon, 02 Jan 2006 15:04:05 -0700","2006-01-02T15:04:05-07:00"),
        ("Mon Aug 10 15:44:11 UTC+0100 2015","2015-08-10T15:44:11+01:00"),
        ("Thu, 4 Jan 2018 17:53:36 +0000","2018-01-04T17:53:36Z"),
        ("Fri Jul 03 2015 18:04:07 GMT+0100 (GMT Daylight Time)","2015-07-03T18:04:07+01:00"),
        ("Sun, 3 Jan 2021 00:12:23 +0800 (GMT+08:00)","2021-01-03T00:12:23+08:00"),

        // 美式日期时间格式
        ("September 17, 2012 10:09am","2012-09-17T10:09:00+08:00"),
        ("September 17, 2012 at 10:09am PST-08:00","2012-09-17T10:09:00-16:00"),
        ("September 17, 2012, 10:10:09","2012-09-17T10:10:09+08:00"),
        ("October 7, 1970","1970-10-07T00:00:00+08:00"),
        ("October 7th, 1970","1970-10-07T00:00:00+08:00"),

        // 欧式日期时间格式
        ("12 Feb 2006, 19:17","2006-02-12T19:17:00+08:00"),
        ("12 Feb 2006 19:17","2006-02-12T19:17:00+08:00"),
        ("14 May 2019 19:11:40.164","2019-05-14T19:11:40.164+08:00"),
        ("7 oct 70","1970-10-07T00:00:00+08:00"),
        ("7 oct 1970","1970-10-07T00:00:00+08:00"),
        ("03 February 2013","2013-02-03T00:00:00+08:00"),
        ("1 July 2013","2013-07-01T00:00:00+08:00"),
        ("2013-Feb-03","2013-02-03T00:00:00+08:00"),

        // Apache日志格式
        ("06/Jan/2008:15:04:05 -0700","2008-01-06T15:04:05-07:00"),
        ("06/Jan/2008 15:04:05 -0700","2008-01-06T15:04:05-07:00"),

        // mm/dd/yy格式
        ("3/31/2014","2014-03-31T00:00:00+08:00"),
        ("03/31/2014","2014-03-31T00:00:00+08:00"),
        ("08/21/71","1971-08-21T00:00:00+08:00"),
        ("8/1/71","1971-08-01T00:00:00+08:00"),
        ("4/8/2014 22:05","2014-04-08T22:05:00+08:00"),
        ("04/08/2014 22:05","2014-04-08T22:05:00+08:00"),
        ("4/8/14 22:05","2014-04-08T22:05:00+08:00"),
        ("04/2/2014 03:00:51","2014-04-02T03:00:51+08:00"),

        // 12小时制时间格式
        ("8/8/1965 12:00:00 AM","1965-08-08T00:00:00+08:00"),
        ("8/8/1965 01:00:01 PM","1965-08-08T13:00:01+08:00"),
        ("8/8/1965 01:00 PM","1965-08-08T13:00:00+08:00"),
        ("8/8/1965 1:00 PM","1965-08-08T13:00:00+08:00"),
        ("8/8/1965 12:00 AM","1965-08-08T00:00:00+08:00"),

        // 带毫秒的时间格式
        ("4/02/2014 03:00:51","2014-04-02T03:00:51+08:00"),
        ("03/19/2012 10:11:59","2012-03-19T10:11:59+08:00"),
        ("03/19/2012 10:11:59.3186369","2012-03-19T10:11:59.3186369+08:00"),
        
        // yyyy/mm/dd格式
        ("2014/3/31","2014-03-31T00:00:00+08:00"),
        ("2014/03/31","2014-03-31T00:00:00+08:00"),
        ("2014/4/8 22:05","2014-04-08T22:05:00+08:00"),
        ("2014/04/08 22:05","2014-04-08T22:05:00+08:00"),
        ("2014/04/2 03:00:51","2014-04-02T03:00:51+08:00"),
        ("2014/4/02 03:00:51","2014-04-02T03:00:51+08:00"),
        ("2012/03/19 10:11:59","2012-03-19T10:11:59+08:00"),
        ("2012/03/19 10:11:59.3186369","2012-03-19T10:11:59.3186369+08:00"),

        // yyyy:mm:dd格式
        ("2014:3:31","2014-03-31T00:00:00+08:00"),
        ("2014:03:31","2014-03-31T00:00:00+08:00"),
        ("2014:4:8 22:05","2014-04-08T22:05:00+08:00"),
        ("2014:04:08 22:05","2014-04-08T22:05:00+08:00"),
        ("2014:04:2 03:00:51","2014-04-02T03:00:51+08:00"),
        ("2014:4:02 03:00:51","2014-04-02T03:00:51+08:00"),
        ("2012:03:19 10:11:59","2012-03-19T10:11:59+08:00"),
        ("2012:03:19 10:11:59.3186369","2012-03-19T10:11:59.3186369+08:00"),

        // ISO 8601格式
        ("2006-01-02T15:04:05+0800","2006-01-02T15:04:05+08:00"),
        ("2009-08-12T22:15:09-07:00","2009-08-12T22:15:09-07:00"),
        ("2009-08-12T22:15:09","2009-08-12T22:15:09+08:00"),
        ("2009-08-12T22:15:09.988","2009-08-12T22:15:09.988+08:00"),
        ("2009-08-12T22:15:09","2009-08-12T22:15:09+08:00"),
        ("2017-07-19T03:21:51.897+0100","2017-07-19T03:21:51.897+01:00"),
        ("2019-05-29T08:41-04","2019-05-29T08:41:00-04:00"),
        
        // 标准日期时间带毫秒
        ("2014-04-26 17:24:37.3186369","2014-04-26T17:24:37.3186369+08:00"),
        ("2012-08-03 18:31:59.257000000","2012-08-03T18:31:59.257+08:00"),
        ("2014-04-26 17:24:37.123","2014-04-26T17:24:37.123+08:00"),
        
        // 简单日期时间
        ("2013-04-01 22:43","2013-04-01T22:43:00+08:00"),
        ("2013-04-01 22:43:22","2013-04-01T22:43:22+08:00"),
        
        // UTC/GMT时间
        ("2014-12-16 06:20:00 UTC","2014-12-16T06:20:00Z"),
        ("2014-12-16 06:20:00 GMT","2014-12-16T06:20:00Z"),
        
        // 12小时制和时区组合
        ("2014-04-26 05:24:37 PM","2014-04-26T17:24:37+08:00"),
        ("2014-04-26 13:13:43 +0800","2014-04-26T13:13:43+08:00"),
        ("2014-04-26 13:13:43 +0800 +08","2014-04-26T13:13:43+08:00"),
        ("2014-04-26 13:13:44 +09:00","2014-04-26T13:13:44+09:00"),
        
        // UTC时间戳格式
        ("2012-08-03 18:31:59.257000000 +0000 UTC","2012-08-03T18:31:59.257Z"),
        ("2015-09-30 18:48:56.35272715 +0000 UTC","2015-09-30T18:48:56.35272715Z"),
        ("2015-02-18 00:12:00 +0000 GMT","2015-02-18T00:12:00Z"),
        ("2015-02-18 00:12:00 +0000 UTC","2015-02-18T00:12:00Z"),
        ("2017-07-19 03:21:51+00:00","2017-07-19T03:21:51Z"),
        
        // 仅日期
        ("2014-04-26","2014-04-26T00:00:00+08:00"),
        
        // 带逗号的毫秒格式
        ("2014-05-11 08:20:13,787","2014-05-11T08:20:13.787+08:00"),
        
        // 带时区的简单日期
        ("2020-07-20+08:00","2020-07-20T00:00:00+08:00"),
        
        // 点分隔的日期格式
        ("3.31.2014","2014-03-31T00:00:00+08:00"),
        ("03.31.2014","2014-03-31T00:00:00+08:00"),
        ("08.21.71","1971-08-21T00:00:00+08:00"),
        ("2014.03.30","2014-03-30T00:00:00+08:00"),
        
        // 紧凑格式
        ("20140601","2014-06-01T00:00:00+08:00"),
        ("20140722105203","2014-07-22T10:52:03+08:00"),
        ("171113 14:14:20","2017-11-13T14:14:20+08:00"),
        
        // Unix时间戳格式
        ("1332151919","2012-03-19T10:11:59+08:00"),
        ("1384216367189","2013-11-12T00:32:47.189+08:00"),
        ("1384216367111222","2013-11-12T00:32:47.111222+08:00"),
        ("1384216367111222333","2013-11-12T00:32:47.111222333+08:00")
    ])

    // 创建解析器实例
    let parser = DateParse.default
    
    // 循环输出解析后的时间
    println("┌────────────────────────────────────────────┬────────────────────────────────────────────┐")
    println("│ 输入日期字符串                              │ 实际解析结果                                │")
    println("├────────────────────────────────────────────┼────────────────────────────────────────────┤")
    
    for (item in mainInputs){
        var ts: DateTime = parser.parseAny(item[0], None, None)
        var actual = ts.toString()
        
        // 使用朴素方法而不是padEnd
        var inputStr = "│ " + item[0]
        while (inputStr.size < 47) {
            inputStr += " "
        }
        
        var outputStr = "│ " + actual
        while (outputStr.size < 46) {
            outputStr += " "
        }
        
        println(inputStr + outputStr + " │")
    }
    println("└────────────────────────────────────────────┴────────────────────────────────────────────┘")

}
```

执行结果如下：

```shell
┌────────────────────────────────────────────┬────────────────────────────────────────────┐
│ 输入日期字符串                              │ 实际解析结果                                │
├────────────────────────────────────────────┼────────────────────────────────────────────┤
│ May 8, 2009 5:57:51 PM                     │ 2009-05-08T17:57:51+08:00                  │
│ oct 7, 1970                                │ 1970-10-07T00:00:00+08:00                  │
│ oct 7, '70                                 │ 1970-10-07T00:00:00+08:00                  │
│ oct. 7, 1970                               │ 1970-10-07T00:00:00+08:00                  │
│ oct. 7, 70                                 │ 1970-10-07T00:00:00+08:00                  │
│ Mon Jan  2 15:04:05 2006                   │ 2006-01-02T15:04:05+08:00                  │
│ Mon Jan  2 15:04:05 MST 2006               │ 2006-01-02T15:04:05-07:00                  │
│ Mon Jan 02 15:04:05 -0700 2006             │ 2006-01-02T15:04:05-07:00                  │
│ Monday, 02-Jan-06 15:04:05 MST             │ 2006-01-02T15:04:05-07:00                  │
│ Mon, 02 Jan 2006 15:04:05 MST              │ 2006-01-02T15:04:05-07:00                  │
│ Tue, 11 Jul 2017 16:28:13 +0200 CEST       │ 2017-07-11T16:28:13+04:00                  │
│ Mon, 02 Jan 2006 15:04:05 -0700            │ 2006-01-02T15:04:05-07:00                  │
│ Mon Aug 10 15:44:11 UTC+0100 2015          │ 2015-08-10T15:44:11+01:00                  │
│ Thu, 4 Jan 2018 17:53:36 +0000             │ 2018-01-04T17:53:36Z                       │
│ Sun, 3 Jan 2021 00:12:23 +0800 (GMT+08:00) │ 2021-01-03T00:12:23+08:00                  │
│ September 17, 2012 10:09am                 │ 2012-09-17T10:09:00+08:00                  │
│ September 17, 2012 at 10:09am PST-08:00    │ 2012-09-17T10:09:00-16:00                  │
│ September 17, 2012, 10:10:09               │ 2012-09-17T10:10:09+08:00                  │
│ October 7, 1970                            │ 1970-10-07T00:00:00+08:00                  │
│ October 7th, 1970                          │ 1970-10-07T00:00:00+08:00                  │
│ 12 Feb 2006, 19:17                         │ 2006-02-12T19:17:00+08:00                  │
│ 12 Feb 2006 19:17                          │ 2006-02-12T19:17:00+08:00                  │
│ 14 May 2019 19:11:40.164                   │ 2019-05-14T19:11:40.164+08:00              │
│ 7 oct 70                                   │ 1970-10-07T00:00:00+08:00                  │
│ 7 oct 1970                                 │ 1970-10-07T00:00:00+08:00                  │
│ 03 February 2013                           │ 2013-02-03T00:00:00+08:00                  │
│ 1 July 2013                                │ 2013-07-01T00:00:00+08:00                  │
│ 2013-Feb-03                                │ 2013-02-03T00:00:00+08:00                  │
│ 06/Jan/2008:15:04:05 -0700                 │ 2008-01-06T15:04:05-07:00                  │
│ 06/Jan/2008 15:04:05 -0700                 │ 2008-01-06T15:04:05-07:00                  │
│ 3/31/2014                                  │ 2014-03-31T00:00:00+08:00                  │
│ 03/31/2014                                 │ 2014-03-31T00:00:00+08:00                  │
│ 08/21/71                                   │ 1971-08-21T00:00:00+08:00                  │
│ 8/1/71                                     │ 1971-08-01T00:00:00+08:00                  │
│ 4/8/2014 22:05                             │ 2014-04-08T22:05:00+08:00                  │
│ 04/08/2014 22:05                           │ 2014-04-08T22:05:00+08:00                  │
│ 4/8/14 22:05                               │ 2014-04-08T22:05:00+08:00                  │
│ 04/2/2014 03:00:51                         │ 2014-04-02T03:00:51+08:00                  │
│ 8/8/1965 12:00:00 AM                       │ 1965-08-08T00:00:00+08:00                  │
│ 8/8/1965 01:00:01 PM                       │ 1965-08-08T13:00:01+08:00                  │
│ 8/8/1965 01:00 PM                          │ 1965-08-08T13:00:00+08:00                  │
│ 8/8/1965 1:00 PM                           │ 1965-08-08T13:00:00+08:00                  │
│ 8/8/1965 12:00 AM                          │ 1965-08-08T00:00:00+08:00                  │
│ 4/02/2014 03:00:51                         │ 2014-04-02T03:00:51+08:00                  │
│ 03/19/2012 10:11:59                        │ 2012-03-19T10:11:59+08:00                  │
│ 03/19/2012 10:11:59.3186369                │ 2012-03-19T10:11:59.3186369+08:00          │
│ 2014/3/31                                  │ 2014-03-31T00:00:00+08:00                  │
│ 2014/03/31                                 │ 2014-03-31T00:00:00+08:00                  │
│ 2014/4/8 22:05                             │ 2014-04-08T22:05:00+08:00                  │
│ 2014/04/08 22:05                           │ 2014-04-08T22:05:00+08:00                  │
│ 2014/04/2 03:00:51                         │ 2014-04-02T03:00:51+08:00                  │
│ 2014/4/02 03:00:51                         │ 2014-04-02T03:00:51+08:00                  │
│ 2012/03/19 10:11:59                        │ 2012-03-19T10:11:59+08:00                  │
│ 2012/03/19 10:11:59.3186369                │ 2012-03-19T10:11:59.3186369+08:00          │
│ 2014:3:31                                  │ 2014-03-31T00:00:00+08:00                  │
│ 2014:03:31                                 │ 2014-03-31T00:00:00+08:00                  │
│ 2014:4:8 22:05                             │ 2014-04-08T22:05:00+08:00                  │
│ 2014:04:08 22:05                           │ 2014-04-08T22:05:00+08:00                  │
│ 2014:04:2 03:00:51                         │ 2014-04-02T03:00:51+08:00                  │
│ 2014:4:02 03:00:51                         │ 2014-04-02T03:00:51+08:00                  │
│ 2012:03:19 10:11:59                        │ 2012-03-19T10:11:59+08:00                  │
│ 2012:03:19 10:11:59.3186369                │ 2012-03-19T10:11:59.3186369+08:00          │
│ 2006-01-02T15:04:05+0800                   │ 2006-01-02T15:04:05+08:00                  │
│ 2009-08-12T22:15:09-07:00                  │ 2009-08-12T22:15:09-07:00                  │
│ 2009-08-12T22:15:09                        │ 2009-08-12T22:15:09+08:00                  │
│ 2009-08-12T22:15:09.988                    │ 2009-08-12T22:15:09.988+08:00              │
│ 2017-07-19T03:21:51.897+0100               │ 2017-07-19T03:21:51.897+01:00              │
│ 2019-05-29T08:41-04                        │ 2019-05-29T08:41:00-04:00                  │
│ 2014-04-26 17:24:37.3186369                │ 2014-04-26T17:24:37.3186369+08:00          │
│ 2012-08-03 18:31:59.257000000              │ 2012-08-03T18:31:59.257+08:00              │
│ 2014-04-26 17:24:37.123                    │ 2014-04-26T17:24:37.123+08:00              │
│ 2013-04-01 22:43                           │ 2013-04-01T22:43:00+08:00                  │
│ 2013-04-01 22:43:22                        │ 2013-04-01T22:43:22+08:00                  │
│ 2014-12-16 06:20:00 UTC                    │ 2014-12-16T06:20:00Z                       │
│ 2014-12-16 06:20:00 GMT                    │ 2014-12-16T06:20:00Z                       │
│ 2014-04-26 05:24:37 PM                     │ 2014-04-26T17:24:37+08:00                  │
│ 2014-04-26 13:13:43 +0800                  │ 2014-04-26T13:13:43+08:00                  │
│ 2014-04-26 13:13:43 +0800 +08              │ 2014-04-26T13:13:43+08:00                  │
│ 2014-04-26 13:13:44 +09:00                 │ 2014-04-26T13:13:44+09:00                  │
│ 2012-08-03 18:31:59.257000000 +0000 UTC    │ 2012-08-03T18:31:59.257Z                   │
│ 2015-09-30 18:48:56.35272715 +0000 UTC     │ 2015-09-30T18:48:56.35272715Z              │
│ 2015-02-18 00:12:00 +0000 GMT              │ 2015-02-18T00:12:00Z                       │
│ 2015-02-18 00:12:00 +0000 UTC              │ 2015-02-18T00:12:00Z                       │
│ 2017-07-19 03:21:51+00:00                  │ 2017-07-19T03:21:51Z                       │
│ 2014-04-26                                 │ 2014-04-26T00:00:00+08:00                  │
│ 2014-05-11 08:20:13,787                    │ 2014-05-11T08:20:13.787+08:00              │
│ 2020-07-20+08:00                           │ 2020-07-20T00:00:00+08:00                  │
│ 3.31.2014                                  │ 2014-03-31T00:00:00+08:00                  │
│ 03.31.2014                                 │ 2014-03-31T00:00:00+08:00                  │
│ 08.21.71                                   │ 1971-08-21T00:00:00+08:00                  │
│ 2014.03.30                                 │ 2014-03-30T00:00:00+08:00                  │
│ 20140601                                   │ 2014-06-01T00:00:00+08:00                  │
│ 20140722105203                             │ 2014-07-22T10:52:03+08:00                  │
│ 171113 14:14:20                            │ 2017-11-13T14:14:20+08:00                  │
│ 1332151919                                 │ 2012-03-19T10:11:59+08:00                  │
│ 1384216367189                              │ 2013-11-12T00:32:47.189+08:00              │
│ 1384216367111222                           │ 2013-11-12T00:32:47.111222+08:00           │
│ 1384216367111222333                        │ 2013-11-12T00:32:47.111222333+08:00        │
└────────────────────────────────────────────┴────────────────────────────────────────────┘
```

### 示例2：时区处理功能示例

功能示例描述: 此示例展示了如何在不同时区解析日期字符串，并进行时区转换。

示例代码如下：

```cangjie
import dateparse.*
import std.time.TimeZone

main() {
    // 创建解析器实例
    let parser = DateParse.default
    
    // 在不同时区解析相同的日期字符串
    let dateUTC = parser.parseIn("2023-01-15 12:00:00", TimeZone.UTC, None)
    let dateLocal = parser.parseLocal("2023-01-15 12:00:00", None)
    
    // 输出结果
    println("UTC时间: " + dateUTC.toString("yyyy-MM-dd HH:mm:ss z"))
    println("本地时间: " + dateLocal.toString("yyyy-MM-dd HH:mm:ss z"))
}
```

执行结果如下：

```shell
UTC时间: 2023-01-15 12:00:00 GMT
本地时间: 2023-01-15 12:00:00 UTC+08:00
```

### 示例3：格式识别功能示例

功能示例描述: 这个示例展示了如何获取日期字符串的格式模板。特别注意：由于本库对原始字符串有所处理，所以最后使用的格式不一定能够直接解析原字符串

示例代码如下：

```cangjie
import dateparse.*
import std.time.*

main() {
    //  创建解析器实例
    let parser = DateParse.default
    
    // 识别各种日期格式
    let format1 = parser.parseFormat("2023-01-15", None, None)
    let format2 = parser.parseFormat("Jan 15, 2023", None, None)

    // 处理后的日期字符串
    let dateStr1 = parser.parseDateStr("2023-01-15", None, None)
    let dateStr2 = parser.parseDateStr("Jan 15, 2023", None, None)

    // 获取处理后的日期字符串和格式模板
    let temp = parser.parseStrAndFormat("2023-01-15", None, None)
    let dateStr3 = temp[0]
    let format3 = temp[1]

    let temp2 = parser.parseStrAndFormat("Jan 15, 2023", None, None)
    let dateStr4 = temp2[0]
    let format4 = temp2[1]
    
    // 输出识别的格式
    println("处理后的日期字符串1: " + dateStr1)
    println("识别的格式1: " + format1)
    println("--------------------------------")
    println("处理后的日期字符串2: " + dateStr2)
    println("识别的格式2: " + format2)
    println("--------------------------------")
    println("处理后的日期字符串3: " + dateStr3)
    println("识别的格式3: " + format3)
    println("--------------------------------")
    println("处理后的日期字符串4: " + dateStr4)
    println("识别的格式4: " + format4)
}
```

执行结果如下：

```shell
处理后的日期字符串1: 2023-01-15
识别的格式1: y-MM-dd
--------------------------------
处理后的日期字符串2: Jan 15, 2023
识别的格式2: MMM dd, y
--------------------------------
处理后的日期字符串3: 01/15/2023
识别的格式3: MM/dd/y
--------------------------------
处理后的日期字符串4: 2023/01/15 15:04:05
识别的格式4: y/MM/dd H:m:s
```

### 示例4：严格解析功能示例

功能示例描述: 此示例展示了如何使用严格解析模式，避免月/日顺序歧义。

示例代码如下：

```cangjie
import dateparse.*

main() {
    // 创建解析器实例
    let parser = DateParse.default
    
    // 配置解析选项
    let opts = [
        ParserOptions.preferMonthFirst(false),  // 优先将第一个数字解析为日期，而非月份
        ParserOptions.retryAmbiguousDateWithSwap(false)  // 不自动尝试交换月/日
    ]
    
    try {
        // 尝试严格解析可能有歧义的日期
        let date = parser.parseStrict("04/05/2023", None, opts)
        println("解析结果: " + date.toString("yyyy-MM-dd"))
    } catch (e: ExceptionAmbiguous) {
        println("日期格式存在歧义: " + e.message)
    } catch (e: Exception) {
        println("解析错误: " + e.message)
    }
    
    // 解析无歧义的日期
    try {
        let date = parser.parseStrict("2023-04-05", None, None)
        println("解析结果: " + date.toString("yyyy-MM-dd"))
    } catch (e: Exception) {
        println("解析错误: " + e.message)
    }
}
```

执行结果如下：

```shell
日期格式存在歧义: This date has ambiguous mm/dd vs dd/mm type format
解析结果: 2023-04-05
```

### 示例5：配置解析选项功能示例

功能示例描述: 该示例展示了如何配置解析选项来自定义解析器的行为。

示例代码如下：

```cangjie
import dateparse.*

main() {
    // 创建解析器实例
    let parser = DateParse.default
    
    var ts = parser.parseAny("04/02/2014 04:08:09 +0000 UTC", None, None)
    println("默认格式解析: ${ts.toString()}")

    let preferMonthFirstTrue = ParserOptions.preferMonthFirst(true)
    ts = parser.parseAny("04/02/2014 04:08:09 +0000 UTC", None, [preferMonthFirstTrue])
    println("美式格式解析: ${ts.toString()}")
    
    let preferMonthFirstFalse = ParserOptions.preferMonthFirst(false)
    ts = parser.parseAny("04/02/2014 04:08:09 +0000 UTC", None, [preferMonthFirstFalse])
    println("欧式格式解析: ${ts.toString()}")
    
    let retryAmbiguousDateWithSwapTrue = ParserOptions.retryAmbiguousDateWithSwap(true)
    ts = DateParse.default.parseAny("13/02/2014 04:08:09 +0000 UTC", None, [retryAmbiguousDateWithSwapTrue])
    println("自动重试解析结果: ${ts.toString()}")
}
```

执行结果如下：

```shell
默认格式解析: 2014-04-02T04:08:09Z
美式格式解析: 2014-04-02T04:08:09Z
欧式格式解析: 2014-02-04T04:08:09Z
自动重试解析结果: 2014-02-13T04:08:09Z
```