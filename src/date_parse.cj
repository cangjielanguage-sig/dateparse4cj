package dateparse

import std.time.*
import std.collection.ArrayList
import std.unicode.*
import std.regex.*
/**
 * DateParse 类提供了解析各种格式日期时间字符串的实用方法
 * 该类是整个日期解析库的主要入口点，为用户提供简单直观的 API
 */
public class DateParse{

    private static let _default: DateParse = DateParse()

    private init() {}

    /**
     * 获取 DateParse 的默认实例
     */
    public static prop default: DateParse {
        get() {
            _default
        }
    }
    
    /**
     * 解析任意格式的日期字符串
     * 自动检测字符串格式并转换为 DateTime 对象，使用 UTC 时区
     * 
     * @param dateStr 要解析的日期字符串
     * @param loc 可选的时区信息，如果不提供则使用本地时区
     * @param opts 可选的解析选项
     * @return 解析后的 DateTime 对象
     */
    public func parseAny(dateStr: String, loc: ?TimeZone, opts: ?Array<ParserOption>): DateTime{
        let p = match (loc){
            case Some(v) => parseTime(dateStr, v, opts)
            case None => parseTime(dateStr, TimeZone.Local, opts)
        }
        return p.parse()
    }

    /**
     * 在指定时区解析日期字符串
     * 自动检测字符串格式并转换为指定时区的 DateTime 对象
     * 
     * @param dateStr 要解析的日期字符串
     * @param loc 目标时区
     * @param opts 可选的解析选项
     * @return 解析后的 DateTime 对象
     */
    public func parseIn(dateStr: String, loc: TimeZone, opts: ?Array<ParserOption>): DateTime{
        let p = parseTime(dateStr, loc, opts)
        return p.parse()
    }

    /**
     * 在本地时区解析日期字符串
     * 自动检测字符串格式并转换为本地时区的 DateTime 对象
     * 
     * @param dateStr 要解析的日期字符串
     * @param opts 可选的解析选项
     * @return 解析后的 DateTime 对象
     */
    public func parseLocal(dateStr: String, opts: ?Array<ParserOption>): DateTime{
        let p = parseTime(dateStr, TimeZone.Local, opts)
        return p.parse()
    }

    /**
     * 解析日期字符串，错误时抛出异常
     * 如果解析失败则会抛出异常而不是返回错误
     * 
     * @param dateStr 要解析的日期字符串
     * @param loc 可选的时区信息，如果不提供则使用 UTC 时区
     * @param opts 可选的解析选项
     * @return 解析后的 DateTime 对象
     * @throws Exception 如果无法解析日期字符串
     */
    public func mustParse(dateStr: String, loc: ?TimeZone, opts: ?Array<ParserOption>): DateTime{
        let p = match (loc){
            case Some(v) => parseTime(dateStr, v, opts)
            case None => parseTime(dateStr, TimeZone.UTC, opts)
        }
        return p.parse()
    }

    /**
     * 获取日期字符串的格式模板
     * 解析日期并返回其格式字符串，而不是 DateTime 对象
     * 
     * @param dateStr 要解析的日期字符串
     * @param loc 可选的时区信息，如果不提供则使用本地时区
     * @param opts 可选的解析选项
     * @return 日期字符串的格式
     */
    public func parseFormat(dateStr: String, loc: ?TimeZone, opts: ?Array<ParserOption>): String{
        let p = match (loc){
            case Some(v) => parseTime(dateStr, v, opts)
            case None => parseTime(dateStr, TimeZone.Local, opts)
        }
        p.parse()
        return String(p.getFormat())
    }

    /**
     * 获取处理后的日期字符串
     * 解析日期并返回字符串，而不是 DateTime 对象
     * 
     * @param dateStr 要解析的日期字符串
     * @param loc 可选的时区信息，如果不提供则使用本地时区
     * @param opts 可选的解析选项
     * @return 日期字符串的格式
     */
    public func parseDateStr(dateStr: String, loc: ?TimeZone, opts: ?Array<ParserOption>): String{
        let p = match (loc){
            case Some(v) => parseTime(dateStr, v, opts)
            case None => parseTime(dateStr, TimeZone.Local, opts)
        }
        p.parse()
        return p.getDateStr()
    }

    /**
     * 获取处理后的日期字符串和格式模板
     * 解析日期并返回字符串，而不是 DateTime 对象
     * 
     * @param dateStr 要解析的日期字符串
     * @param loc 可选的时区信息，如果不提供则使用本地时区
     * @param opts 可选的解析选项
     * @return 日期字符串的格式
     */
    public func parseStrAndFormat(dateStr: String, loc: ?TimeZone, opts: ?Array<ParserOption>): Array<String>{
        let p = match (loc){
            case Some(v) => parseTime(dateStr, v, opts)
            case None => parseTime(dateStr, TimeZone.Local, opts)
        }
        p.parse()
        return [p.getDateStr(),String(p.getFormat())]
    }

    /**
     * 严格解析日期字符串
     * 如果日期格式存在歧义（如月/日顺序不确定）则抛出异常
     * 
     * @param dateStr 要解析的日期字符串
     * @param loc 可选的时区信息，如果不提供则使用本地时区
     * @param opts 可选的解析选项
     * @return 解析后的 DateTime 对象
     * @throws ExceptionAmbiguous 如果日期格式存在歧义
     */
    public func parseStrict(dateStr: String, loc: ?TimeZone, opts: ?Array<ParserOption>): DateTime{
        let p = match (loc){
            case Some(v) => parseTime(dateStr, v, opts)
            case None => parseTime(dateStr, TimeZone.Local, opts)
        }
        if (p.getAmbiguousMD()) {
            throw ExceptionAmbiguous()
        }
        return p.parse()
    }

    /**
     * 解析日期时间字符串的核心方法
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
     * 状态机处理的主要日期格式类型:
     * - 数字日期: 20060102, 2006-01-02
     * - 带字母月份: 2006-Jan-02, 29-Jun-2016
     * - 带分隔符: 2006/01/02, 2006.01.02
     * - 带时区: GMT+0800, -0700, Z
     * - 带时间: 15:04:05, 3:04PM
     * - 带毫秒: .999999
     * - 中文格式: 年月日
     * 
     * @param dateStr 要解析的日期字符串
     * @param loc 时区信息
     * @param opts 可选的解析选项
     * @return 配置好的 Parser 对象
     * @throws ExceptionUnknown 如果无法识别日期格式
     */
    public func parseTime(dateStr: String, loc: TimeZone, opts: ?Array<ParserOption>): Parser{

        var standardDateStr = dateStrPretreatment(dateStr)

        var p = Parser.newParser(standardDateStr, loc, opts)
        p = doParseTime(p, standardDateStr, dateStr, loc, opts)
        
        if(p.getRetryAmbiguousDateWithSwap()){
            // 如果月份超出范围，说明日期和月份需要交换
            // 这是因为日期被错误解释为月份导致值溢出
            // 通过重试这种情况，我们可以在不做任何假设的情况下修复常见问题

            try {
                if(p.getAmbiguousMD()){
                    // 如果解析出错并且错误信息包含"Month value must be in [1, 12]"
                    // 在函数退出前交换，以减少需要应用的范围
                    p.parse()
                }
            }
            catch(e: Exception) {
                if(e.toString().contains("Month value must be in [1, 12]")){
                    // 创建反转偏好的选项
                    let preferMonthFirst = ParserOptions.preferMonthFirst(!p.getPreferMonthFirst())
                    // 关闭重试以避免无限递归
                    let retryAmbiguousDateWithSwap = ParserOptions.retryAmbiguousDateWithSwap(false)
                    // 修改选项
                    var modifiedOpts = [preferMonthFirst, retryAmbiguousDateWithSwap]
                    // 使用新选项重新解析
                    p = parseTime(standardDateStr, loc, modifiedOpts)
                }
            } 
        }
        return p
    }

    // 解析日期时间字符串的核心方法
    private func doParseTime(inputParser: Parser, standardDateStr: String, dateStr: String, loc: TimeZone, opts: ?Array<ParserOption>): Parser{

        var p = inputParser
        var i = -1
        var iterRunes = false
        while (i < standardDateStr.size - 1 && !iterRunes) {
            i += 1

            let infoTuple = Rune.fromUtf8(standardDateStr.toArray(), i)
            let r: Rune = infoTuple[0]
            let bytesConsumed: Int64 = infoTuple[1]
            if(bytesConsumed > 1){
                i += (bytesConsumed - 1)
            }

            match (p.getStateDate()) {
                case DateState.dateStart => 
                    if(r.isAsciiNumber()){
                        p.setStateDate(DateState.dateDigit)
                    }else if (r.isAsciiLetter()) {
                        p.setStateDate(DateState.dateAlpha)
                    }else {
                        throw ExceptionUnknown(dateStr)
                    }

                case DateState.dateDigit =>
                    match (r) {
                        case r'-' =>
                            // 2006-01-02
                            // 2013-Feb-03
                            // 13-Feb-03
                            // 29-Jun-2016
                            if(i == 4){
                                p.setStateDate(DateState.dateYearDash)
                                p.setYeari(0)
                                p.setYearlen(i)
                                p.setMoi(i + 1)
                                p.set(0, "y")
                            }else{
                                p.setStateDate(DateState.dateDigitDash)
                            }
                        case r'/' =>
                            // 08/May/2005
                            // 03/31/2005
                            // 2014/02/24
                            p.setStateDate(DateState.dateDigitSlash)
                            if (i == 4) {
                                p.setYearlen(i)
                                p.setMoi(i + 1)
                                p.setYear()
                                p.setStateDate(DateState.dateDigitYearSlash)
                            }else {
                                if (i + 2 < p.getDateStr().size && standardDateStr[i+1].isAsciiLetter()) {
                                    p.setStateDate(DateState.dateDigitSlashAlpha)
                                    p.setMoi(i + 1)
                                    p.setDaylen(2)
                                    p.setDayi(0)
                                    p.setDay()
                                    continue
                                }
                                p.setAmbiguousMD(true)
                                if(p.getPreferMonthFirst()){
                                    if (p.getMolen() == 0) {
                                        p.setMolen(i)
                                        p.setMonth()
                                        p.setDayi(i + 1)
                                    }
                                }else {
                                    if (p.getDaylen() == 0) {
                                        p.setDaylen(i)
                                        p.setDay()
                                        p.setMoi(i + 1)
                                    }
                                }
                            }
                        
                        case r':' =>
                            // 15:04:05
                            // 2006:01:02
                            // 03:31:2005
                            p.setStateDate(DateState.dateDigitColon)
                            if (i == 4) {
                                p.setYearlen(i)
                                p.setMoi(i + 1)
                                p.setYear()
                            }else {
                                p.setAmbiguousMD(true)
                                if(p.getPreferMonthFirst()){
                                    if (p.getMolen() == 0) {
                                        p.setMolen(i)
                                        p.setMonth()
                                        p.setDayi(i + 1)
                                    }
                                }
                            }
                        
                        case r'.' =>
                            // 2014.05.26
                            // 3.31.2014
                            // 08.21.71
                            // 2014.05
                            p.setStateDate(DateState.dateDigitDot)
                            if (i == 4) {
                                p.setYearlen(i)
                                p.setMoi(i + 1)
                                p.setYear()
                            }else {
                                p.setAmbiguousMD(true)
                                p.setMoi(0)
                                p.setMolen(i)
                                p.setMonth()
                                p.setDayi(i + 1)
                            }

                        case r' ' =>
                            // 18 January 2018
                            // 8 January 2018
                            // 8 Jan 2018
                            // 12 Feb 2006
                            // 4 Apr 2014
                            if (i == 6) {
                                p.setStateDate(DateState.dateDigitSt)
                            }else {
                                p.setStateDate(DateState.dateDigitWs)
                                p.setDayi(0)
                                p.setDaylen(i)
                            }
                        
                        case r'年' =>
                            // 2006年01月02日
                            // 2006年1月2日
                            p.setStateDate(DateState.dateDigitChineseYear)
                        case r',' =>
                            throw ExceptionUnknown(dateStr)
                        case _ =>
                            continue
                    }
                    p.setPart1Len(i)

                case DateState.dateDigitSt =>
                    // 060102
                    // 060102 15:04
                    p.set(0, "yyMMd")
                    i = i - 1
                    p.setStateTime(TimeState.timeStart)
                    iterRunes = true
                    break

                case DateState.dateYearDash =>
                    match (r) {
                        case r'-' =>
                            // 2006-01-02
                            // 2013-Feb-03
                            // 2013-2-3
                            p.setMolen(i - p.getMoi())
                            p.setDayi(i + 1)
                            p.setStateDate(DateState.dateYearDashDash)
                            p.setMonth()

                        case _ =>
                            if (r.isAsciiLetter()) {
                                // 2006-Jan-02
                                p.setStateDate(DateState.dateYearDashAlphaDash)
                            }
                    }

                case DateState.dateYearDashDash =>
                    match (r) {
                        case r'+' | r'-' =>
                            // 2006-01-02T15:04:05+0000
                            // 2006-01-02T15:04:05-0700
                            p.setOffseti(i)
                            p.setDaylen(i - p.getDayi())
                            p.setStateDate(DateState.dateYearDashDashOffset)
                            p.setDay()

                        case r' ' =>
                            // 2006-01-02 15:04:05
                            // 2006-01-02 03:04:05 PM
                            p.setDaylen(i - p.getDayi())
                            p.setStateDate(DateState.dateYearDashDashWs)
                            p.setStateTime(TimeState.timeStart)
                            p.setDay()
                            iterRunes = true
                            break

                        case r'T' =>
                            // 2006-01-02T15:04:05
                            // 2006-01-02T15:04:05.999999
                            // 2006-01-02T15:04:05-0700
                            p.setDaylen(i - p.getDayi())
                            p.setStateDate(DateState.dateYearDashDashT)
                            p.setStateTime(TimeState.timeStart)
                            p.setDay()
                            iterRunes = true
                            break

                        case _ => ()
                    }

                case DateState.dateYearDashDashT => 
                    ()

                case DateState.dateYearDashDashOffset =>
                    match (r) {
                        case ':' =>
                        // 2006-01-02T15:04:05.999999Z-07:00
                        // 2006-01-02T15:04:05-07:00
                        p.set(p.getOffseti(), "ZZZZ")

                        case _ => ()
                    }
                
                case DateState.dateYearDashAlphaDash =>
                    match (r) {
                        case r'-' =>
                            // 2013-Feb-03
                            // 2013-Feb-3
                            p.setMolen(i - p.getMoi())
                            p.set(p.getMoi(), "MMM")
                            p.setDayi(i + 1)

                        case _ => ()
                    }

                case DateState.dateDigitDash =>
                    if (r.isAsciiLetter()) {
                        // 13-Feb-03
                        // 29-Jun-2016
                        p.setStateDate(DateState.dateDigitDashAlpha)
                        p.setMoi(i)
                    }else {
                        throw ExceptionUnknown(dateStr)
                    }

                case DateState.dateDigitDashAlpha =>
                    match (r) {
                        case r'-' =>
                            // 13-Feb-03
                            // 28-Feb-03
                            // 29-Jun-2016
                            p.setMolen(i - p.getMoi())
                            p.set(p.getMoi(), "MMM")
                            p.setYeari(i + 1)
                            p.setStateDate(DateState.dateDigitDashAlphaDash)

                        case _ => ()
                    }

                case DateState.dateDigitDashAlphaDash =>
                    match (r) {
                        case r' ' =>
                            // 13-Feb-03 15:04:05
                            // 29-Jun-2016 15:04:05
                            let length = i - (p.getMoi() + p.getMolen() + 1)
                            if (length == 4) {
                                p.setYearlen(4)
                                p.set(p.getYeari(), "y")
                                p.setDayi(0)
                                p.setDaylen(p.getPart1Len())
                                p.setDay()
                            }else if (length == 2) {
                                p.setAmbiguousMD(true)
                                p.setYearlen(2)
                                p.set(p.getYeari(), "yy")
                                p.setDayi(0)
                                p.setDaylen(p.getPart1Len())
                                p.setDay()
                            }
                            p.setStateTime(TimeState.timeStart)
                            iterRunes = true
                            break

                        case _ => ()
                    }

                case DateState.dateDigitYearSlash =>
                    match (r) {
                        case r' ' | r':'=>
                            // 2014/07/10 06:55:38
                            // 2014/07/10 06:55:38 AM
                            p.setStateTime(TimeState.timeStart)
                            if (p.getDaylen() == 0) {
                                p.setDaylen(i - p.getDayi())
                                p.setDay()
                            }
                            iterRunes = true
                            break
                        
                        case r'/' =>
                            // 2014/06/03
                            // 2014/1/2
                            // 2014/01/02
                            if (p.getMolen() == 0) {
                                p.setMolen(i - p.getMoi())
                                p.setMonth()
                                p.setDayi(i + 1)
                            }

                        case _ => ()
                    }

                case DateState.dateDigitSlashAlpha =>
                    match (r) {
                        case r'/' =>
                            // 08/May/2005
                            // 8/May/2005
                            if (p.getMolen() == 0) {
                                p.set(p.getMoi(), "MMM")
                                p.setYeari(i + 1)
                            }

                        case r' ' | r':' =>
                            // 08/May/2005 15:04:05
                            // 08/May/2005 03:04:05 PM
                            p.setStateTime(TimeState.timeStart)
                            if(p.getYearlen() == 0){
                                p.setYearlen(i - p.getYeari())
                                p.setYear()
                            }
                            iterRunes = true
                            break
                        
                        case _ => ()
                    }
                
                case DateState.dateDigitSlash =>
                    match (r) {
                        case r'/' =>
                            // MM/DD/YYYY or DD/MM/YYYY
                            // 03/31/2005
                            // 31/03/2005
                            // 08/08/2005
                            if (p.getPreferMonthFirst()) {
                                if (p.getDaylen() == 0) {
                                    p.setDaylen(i - p.getDayi())
                                    p.setDay()
                                    p.setYeari(i + 1)
                                }
                            }else{
                                if (p.getMolen() == 0) {
                                    p.setMolen(i - p.getMoi())
                                    p.setMonth()
                                    p.setYeari(i + 1)
                                }
                            }

                        case r' ' =>
                            // 03/31/2005 15:04:05
                            // 31/03/2005 15:04:05
                            p.setStateTime(TimeState.timeStart)
                            if(p.getYearlen() == 0){
                                p.setYearlen(i - p.getYeari())
                                p.setYear()
                            }
                            iterRunes = true
                            break

                        case _ => ()
                    }

                case DateState.dateDigitColon =>
                    match (r) {
                        case r' ' =>
                            // 15:04:05 2018-01-15
                            // 13:07:02 2006/01/02
                            p.setStateTime(TimeState.timeStart)
                            if(p.getYearlen() == 0){
                                p.setYearlen(i - p.getYeari())
                                p.setYear()
                            }else if(p.getDaylen() == 0){
                                p.setDaylen(i - p.getDayi())
                                p.setDay()
                            }
                            iterRunes = true
                            break
                        
                        case r':' =>
                            // 15:04:05
                            // 03:04:05
                            if (p.getYearlen() > 0) {
                                if (p.getMolen() == 0) {
                                    p.setMolen(i - p.getMoi())
                                    p.setMonth()
                                    p.setDayi(i + 1)
                                }
                            }else if (p.getPreferMonthFirst()) {
                                if (p.getDaylen() == 0) {
                                    p.setDaylen(i - p.getDayi())
                                    p.setDay()
                                    p.setYeari(i + 1)
                                }
                            }
                        
                        case _ => ()
                    }
                
                case DateState.dateDigitWs =>
                    match (r) {
                        case r' ' =>
                            // 18 January 2018
                            // 8 January 2018
                            // 12 Feb 2006
                            // 4 Apr 2014
                            p.setYeari(i + 1)
                            p.setDayi(0)
                            p.setDaylen(p.getPart1Len())
                            p.setDay()
                            p.setStateTime(TimeState.timeStart)
                            if (i > (p.getDaylen() + " MMM".size)) {
                                p.setStateDate(DateState.dateDigitWsMolong)
                            }else {
                                p.setMoi(p.getDaylen() + 1)
                                p.setMolen(i - p.getMoi())
                                p.set(p.getMoi(), "MMM")
                                p.setStateDate(DateState.dateDigitWsMoYear)
                            }
                        
                        case _ => ()
                    }

                case DateState.dateDigitWsMoYear =>
                    match (r) {
                        case r',' =>
                            // 12 Feb, 2006
                            // 4 Apr, 2014
                            p.setYearlen(i - p.getYeari())
                            p.setYear()
                            i += 1
                            iterRunes = true
                        break

                        case r' ' =>
                            // 12 Feb 2006
                            // 4 Apr 2014
                            p.setYearlen(i - p.getYeari())
                            p.setYear()
                            iterRunes = true
                            break

                        case _ => ()
                    }

                case DateState.dateDigitWsMolong => 
                    ()

                case DateState.dateDigitChineseYear =>
                    match (r) {
                        case r' ' =>
                            // 2006年01月02日 15:04:05
                            p.setStateDate(DateState.dateDigitChineseYearWs)
                            break

                        case _ => ()
                    }

                case DateState.dateDigitDot =>
                    match (r) {
                        case r'.' =>
                            if (p.getMoi() == 0) {
                                p.setDaylen(i - p.getDayi())
                                p.setYeari(i + 1)
                                p.setDay()
                                p.setStateDate(DateState.dateDigitDotDot)
                            }else {
                                p.setMolen(i - p.getMoi())
                                p.setDayi(i + 1)
                                p.setMonth()
                                p.setStateDate(DateState.dateDigitDotDot)
                            }

                        case _ => ()
                    }

                case DateState.dateDigitDotDot => 
                    ()

                case DateState.dateAlpha =>
                    match (r) {
                        case r' ' =>
                            if (i > 3) {
                                var month = ArrayList<Rune>()
                                for(index in 0..i){
                                    month.append(Rune(standardDateStr[index]).toLowerCase())
                                }

                                if (p.isMonthFull(String(month))) {
                                    p.setFullMonth(String(month))

                                    if (standardDateStr.size - i < 10) {
                                        p.setStateDate(DateState.dateAlphaWsMonth)
                                    }else {
                                        p.setStateDate(DateState.dateAlphaWsMore)
                                    }
                                    p.setDayi(i + 1)
                                }
                            }else {
                                var maybeDay = ArrayList<Rune>()
                                for(index in 0..i){
                                    maybeDay.append(Rune(standardDateStr[index]).toLowerCase())
                                }

                                if (p.isDay(String(maybeDay))) {
                                    return parseTime(standardDateStr[i+1..standardDateStr.size], loc, None)
                                }
                                p.setStateDate(DateState.dateAlphaWs)
                            }

                        case r',' =>
                            if (i == 3) {
                                p.setStateDate(DateState.dateWeekdayAbbrevComma)
                                p.set(0, "www")
                            }else {
                                p.setStateDate(DateState.dateWeekdayComma)
                                p.setSkip(i + 2)
                                i += 1
                            }

                        case r'.' =>
                            p.setStateDate(DateState.dateAlphaPeriodWsDigit)
                            if (i == 3) {
                                p.setMolen(i)
                                p.set(0, "MMM")
                            }else if (i == 4) {
                                return parseTime(standardDateStr[0..i]+standardDateStr[i+1..standardDateStr.size], loc, opts)
                            }else{
                                throw ExceptionUnknown(dateStr)
                            }
                        case _ => ()
                    }

                case DateState.dateAlphaWs =>
                    match {
                        case r.isAsciiLetter() =>
                            // Mon Jan _2 15:04:05 2006
                            // Mon Jan _2 15:04:05 MST 2006
                            p.set(0, "www")
                            p.setStateDate(DateState.dateAlphaWsAlpha)
                            p.set(i, "MMM")
                        
                        case r.isAsciiNumber() =>
                            // Jan 02 2006
                            // Jan 2 2006 15:04:05
                            p.set(0, "MMM")
                            p.setStateDate(DateState.dateAlphaWsDigit)
                            p.setDayi(i)

                        case _ => ()
                    }

                case DateState.dateAlphaWsDigit =>
                    match {
                        case r == r',' =>
                            // Jan 02, 2006
                            // Jan 2, 2006 15:04:05
                            p.setDaylen(i - p.getDayi())
                            p.setDay()
                            p.setStateDate(DateState.dateAlphaWsDigitMore)

                        case r == r' ' =>
                            // Jan 02 2006
                            // Jan 2 2006 15:04:05
                            p.setDaylen(i - p.getDayi())
                            p.setDay()
                            p.setYeari(i + 1)
                            p.setStateDate(DateState.dateAlphaWsDigitYearmaybe)
                            p.setStateTime(TimeState.timeStart)

                        case r.isAsciiLetter() =>
                            // Jan 2nd 2006
                            // Jan 2nd, 2006 15:04:05
                            p.setStateDate(DateState.dateAlphaWsMonthSuffix)
                            i -= 1

                        case _ => ()
                    }
                
                case DateState.dateAlphaWsDigitYearmaybe =>
                    match (r) {
                        case r':' =>
                            // Jan 02 15:04:05 2006
                            // Jan 2 15:04:05 MST 2006
                            i = i - 3
                            p.setStateDate(DateState.dateAlphaWsDigit)
                            p.setYeari(0)
                            iterRunes = true
                            break
                            
                        case r' ' =>
                            // Jan 02 2006 15:04:05
                            // Jan 2 2006 MST
                            p.setYearlen(i - p.getYeari())
                            p.setYear()
                            iterRunes = true
                            break

                        case _ => ()
                    }
                
                case DateState.dateAlphaWsDigitMore => 
                    match (r) {
                        case r' ' =>
                            // Jan 02, 2006 15:04:05
                            // Jan 2, 2006 MST
                            p.setYeari(i + 1)
                            p.setStateDate(DateState.dateAlphaWsDigitMoreWs)

                        case _ => ()
                    }

                case DateState.dateAlphaWsDigitMoreWs =>
                    match (r) {
                        case r'\\' =>
                            // Jan 02, 2006\
                            p.setYeari(i + 1)

                        case r' ' | r',' =>
                            // Jan 02, 2006 15:04:05
                            // Jan 2, 2006, MST
                            p.setStateDate(DateState.dateAlphaWsDigitMoreWsYear)
                            p.setYearlen(i - p.getYeari())
                            p.setYear()
                            p.setStateTime(TimeState.timeStart)
                            iterRunes = true
                            break

                        case _ => ()
                    }

                case DateState.dateAlphaWsMonth =>
                    match (r) {
                        case r' ' | r',' =>
                            // January 02 2006
                            // January 2 2006 15:04:05
                                if (p.getDaylen() == 0) {
                                p.setDaylen(i - p.getDayi())
                                p.setDay()
                            }
                        
                        case r's' | r'S' | r'r' | r'R' | r't' | r'T' | r'n' | r'N' =>
                            // January 2nd 2006
                            // January 2nd, 2006 15:04:05
                            i -= 1
                            p.setStateDate(DateState.dateAlphaWsMonthSuffix)

                        case _ =>
                            if (p.getDaylen() > 0 && p.getYeari() == 0) {
                                p.setYeari(i)
                            }
                    }

                case DateState.dateAlphaWsMonthMore =>
                    match (r) {
                        case r',' =>
                            // January 02, 2006 15:04:05
                            // January 2, 2006 MST
                            p.setYearlen(i - p.getYeari())
                            p.setYear()
                            p.setStateTime(TimeState.timeStart)
                            i += 1
                            iterRunes = true
                            break

                        case r' ' =>
                            // January 02 2006 15:04:05
                            // January 2 2006 MST
                            p.setYearlen(i - p.getYeari())
                            p.setYear()
                            p.setStateTime(TimeState.timeStart)
                            iterRunes = true
                            break

                        case _ => ()
                    }

                case DateState.dateAlphaWsMonthSuffix =>
                    match (r) {
                        case r't' | r'T' =>
                            // January 1st 2006
                            // January 1st, 2006 15:04:05
                            if (p.nextIs(i, r'h') || p.nextIs(i, r'H')) {
                                if (standardDateStr.size > i + 2) {
                                    return parseTime(standardDateStr[0..i]+standardDateStr[i+2..standardDateStr.size], loc, opts)
                                }
                            }

                        case r'n' | r'N' =>
                            // January 2nd 2006
                            // January 2nd, 2006 15:04:05
                            if (p.nextIs(i, r'd') || p.nextIs(i, r'D')) {
                                if (standardDateStr.size > i + 2) {
                                    return parseTime(standardDateStr[0..i]+standardDateStr[i+2..standardDateStr.size], loc, opts)
                                }
                            }

                        case r's' | r'S' =>
                            // January 1st 2006
                            // January 1st, 2006 15:04:05
                            if (p.nextIs(i, r't') || p.nextIs(i, r'T')) {
                                if (standardDateStr.size > i + 2) {
                                    return parseTime(standardDateStr[0..i]+standardDateStr[i+2..standardDateStr.size], loc, opts)
                                }
                            }

                        case r'r' | r'R' =>
                            // January 3rd 2006
                            // January 3rd, 2006 15:04:05
                            if (p.nextIs(i, r'd') || p.nextIs(i, r'D')) {
                                if (standardDateStr.size > i + 2) {
                                    return parseTime(standardDateStr[0..i]+standardDateStr[i+2..standardDateStr.size], loc, opts)
                                }
                            }

                        case _ => ()
                    }

                case DateState.dateAlphaWsMore =>
                    match {
                        case r == r',' =>
                            // January 02, 2006 15:04:05
                            // January 2, 2006 MST
                            if (p.nextIs(i, r' ')) {
                                p.setDaylen(i - p.getDayi())
                                p.setDay()
                                p.setYeari(i + 2)
                                p.setStateDate(DateState.dateAlphaWsMonthMore)
                                i += 1
                            }

                        case r == r' ' =>
                            // January 02 2006 15:04:05
                            // January 2 2006 MST
                                    p.setDaylen(i - p.getDayi())
                                    p.setDay()
                                    p.setYeari(i + 1)
                            p.setStateDate(DateState.dateAlphaWsMonthMore)

                        case r.isAsciiNumber() =>
                            continue

                        case r.isAsciiLetter() =>
                            // January 2nd 2006
                            // January 2nd, 2006 15:04:05
                            p.setDaylen(i - p.getDayi())
                            p.setDay()
                            p.setStateDate(DateState.dateAlphaWsMonthSuffix)
                            i -= 1

                        case _ => ()
                    }

                case DateState.dateAlphaPeriodWsDigit =>
                    match {
                        case r == r' ' => ()

                        case r.isAsciiNumber() =>
                            // Jan. 02 2006
                            // Jan. 2 2006 15:04:05
                            p.setStateDate(DateState.dateAlphaWsDigit)
                            p.setDayi(i)

                        case _ => 
                            throw ExceptionUnknown(standardDateStr)
                    }

                case DateState.dateWeekdayComma =>
                    if (p.getDayi() == 0){
                        p.setDayi(i)
                    }

                    match (r) {
                        case r' ' | r'-' =>
                            // Monday, 02 Jan 2006 15:04:05 MST
                            // Monday, 02-Jan-06 15:04:05 MST
                            if (p.getMoi() == 0) {
                                p.setMoi(i + 1)
                                p.setDaylen(i - p.getDayi())
                                p.setDay()
                            }else if (p.getYeari() == 0) {
                                p.setYeari(i + 1)
                                p.setMolen(i - p.getMoi())
                                p.set(p.getMoi(), "MMM")
                            }else {
                                p.setStateTime(TimeState.timeStart)
                                iterRunes = true
                                break
                            }

                        case _ => ()
                    }

                case DateState.dateWeekdayAbbrevComma =>
                    match (r) {
                        case r' ' | r'-' =>
                            // Mon, 02 Jan 2006 15:04:05 MST
                            // Mon, 02-Jan-06 15:04:05 MST
                            // Thu, 13 Jul 2017 08:58:40 +0100
                            if (p.getDayi() == 0) {
                                p.setDayi(i + 1)
                            }else if (p.getMoi() == 0) {
                                p.setDaylen(i - p.getDayi())
                                p.setDay()
                                p.setMoi(i + 1)
                            }else if( p.getYeari() == 0){
                                p.setMolen(i - p.getMoi())
                                p.set(p.getMoi(), "MMM")
                                p.setYeari(i + 1)
                            } else {
                                p.setYearlen(i - p.getYeari())
                                p.setYear()
                                p.setStateTime(TimeState.timeStart)
                                iterRunes = true
                                break
                            }
                case _ => ()
                        }

                    
                case _ => 
                    iterRunes = true
                    break
            }
        }

        // 按理来说，for循环正常结束的话，最后的i值会比现在大1
        // 非正常结束的话，就不变了
        if(!iterRunes){
            i += 1
        }

        p.coalesceDate(i)

        if (p.getStateTime() == TimeState.timeStart) {
            if (i < standardDateStr.size) {
                i += 1
            }

            while(i < standardDateStr.size){ 
                let r = Rune(standardDateStr[i])
                if (r != r' ') {
                    break
                }
                i += 1
            }

            var iterTimeRunes = false
            i -= 1
            while (i < standardDateStr.size - 1 && !iterTimeRunes) {
                i += 1
                let r = Rune(standardDateStr[i])

                match (p.getStateTime()) {
                    case TimeState.timeStart =>
                        if (p.getHouri() == 0) {
                            p.setHouri(i)
                        }

                        match (r) {
                            case r',' =>
                                // 15:04:05,999
                                var ds = p.getDateStr().toRuneArray()
                                ds[i] = r'.'
                                return parseTime(String(ds), loc, opts)
                            
                            case r'-' | r'+' =>
                                // 15:04:05+0700
                                // 15:04:05-0700
                                // 15:04:05+07:00
                                // 15:04:05-07:00
                                p.setStateTime(TimeState.timeOffset)
                                if (p.getSeci() == 0) {
                                    p.setMinlen(i - p.getMini())
                                }else {
                                    if (p.getSeclen() == 0) {
                                        p.setSeclen(i - p.getSeci())
                                    }
                                    if (p.getMsi() > 0 && p.getMslen() == 0) {
                                        p.setMslen(i - p.getMsi())
                                    }
                                }
                                p.setOffseti(i)

                            case r'.' =>
                                // 15:04:05.999
                                // 15:04:05.999999
                                // 15:04:05.999999999
                                p.setStateTime(TimeState.timePeriod)
                                p.setSeclen(i - p.getSeci())
                                p.setMsi(i + 1)

                            case r'Z' =>
                                // 15:04:05Z
                                // 15:04:05.999Z
                                p.setStateTime(TimeState.timeZ)
                                if (p.getSeci() == 0) {
                                    p.setMinlen(i - p.getMini())
                                }else {
                                    p.setSeclen(i - p.getSeci())
                                }
                                p.setLoc(TimeZone.UTC)

                            case r'a' | r'A' =>
                                if (p.nextIs(i, r't') || p.nextIs(i, r'T')) {
                                    // at 5:00pm
                                    // at 5:00 pm
                                    i += 1
                                    if (p.nextIs(i, r' ')) {
                                        i += 1
                                        p.setHouri(0)
                                    }
                                }else {
                                    match {
                                        case r == r'a' && p.nextIs(i, r'm') =>
                                            // 3:04am
                                            // 3:04 am
                                            p.coalesceTime(i)
                                            p.set(i, "a")

                                        case r == r'A' && p.nextIs(i, r'M') =>
                                            // 3:04AM
                                            // 3:04 AM
                                            p.coalesceTime(i)
                                            p.set(i, "a")

                                        case _ => ()
                                    }
                                }

                            case r'p' | r'P' =>
                                match {
                                    case r == r'p' && p.nextIs(i, r'm') =>
                                        // 3:04pm
                                        // 3:04 pm
                                        p.coalesceTime(i)
                                        p.set(i, "a")

                                    case r == r'P' && p.nextIs(i, r'M') =>
                                        // 3:04PM
                                        // 3:04 PM
                                        p.coalesceTime(i)
                                        p.set(i, "a")

                                    case _ => ()
                                }

                            case r' ' =>
                                // 15:04:05 MST
                                // 15:04:05 -0700
                                p.coalesceTime(i)
                                p.setStateTime(TimeState.timeWs)

                            case r':' =>
                                if (p.getMini() == 0) {
                                    // 15:04
                                    // 15:04:05
                                    p.setMini(i + 1)
                                    p.setHourlen(i - p.getHouri())
                                }else if (p.getSeci() == 0) {
                                    // 15:04:05
                                    p.setSeci(i + 1)
                                    p.setMinlen(i - p.getMini())
                                }else if (p.getSeci() > 0) {
                                    // 15:04:05:999
                                    p.setSeclen(i - p.getSeci())
                                    p.set(p.getSeci(), "s")
                                    p.setMsi(i + 1)

                                    p.set(i,".")
                                    p.setDateStr(standardDateStr[0..i]+"."+standardDateStr[i+1..standardDateStr.size])
                                }

                            case _ => ()
                        }

                    case TimeState.timeOffset =>
                        if (r == r':') {
                            // +07:00
                            // -07:00
                            p.setStateTime(TimeState.timeOffsetColon)
                        }

                    case TimeState.timeWs =>
                        match (r) {
                            case r'A' | r'P' =>
                                // 3:04 PM
                                // 3:04 AM
                                p.setTzi(i)
                                p.setStateTime(TimeState.timeWsAMPMMaybe)

                            case r'+' | r'-' =>
                                // 15:04:05 -0700
                                // 15:04:05 +0700
                                p.setOffseti(i)
                                p.setStateTime(TimeState.timeWsOffset)

                            case _ => 
                                if (r.isAsciiLetter()) {
                                    // 15:04:05 MST
                                    // 15:04:05 UTC
                                    p.setTzi(i)
                                    p.setStateTime(TimeState.timeWsAlpha)
                                }else if (r.isAsciiNumber()) {
                                    // 15:04:05 2006
                                    p.setStateTime(TimeState.timeWsYear)
                                    p.setYeari(i)
                                }
                        }

                    case TimeState.timeWsAlpha =>
                        match (r) {
                            case r'+' | r'-' =>
                                // 15:04:05 MST-0700
                                // 15:04:05 MST+0700
                                p.setTzlen(i - p.getTzi())
                                p.set(p.getTzi(), "ZZ")
                                p.setStateTime(TimeState.timeWsAlphaZoneOffset)
                                p.setOffseti(i)

                            case r' ' =>
                                // 15:04:05 MST 2006
                                // 15:04:05 MST -0700
                                p.setTzlen(i - p.getTzi())
                                p.set(p.getTzi(), "ZZ")
                                p.setStateTime(TimeState.timeWsAlphaWs)
                                p.setYeari(i + 1)

                            case _ => ()
                        }
                    
                    case TimeState.timeWsAlphaWs => 
                        ()

                    case TimeState.timeWsAlphaZoneOffset => 
                        match (r) {
                            case r' ' =>
                                // 15:04:05 MST-0700 2006
                                p.set(p.getOffseti(), "ZZ")
                                if (p.getYeari() == 0) {
                                    p.setYeari(i + 1)
                                }
                                p.setStateTime(TimeState.timeWsAlphaZoneOffsetWs)

                            case _ => ()
                        }

                    case TimeState.timeWsAlphaZoneOffsetWs => 
                        if (r.isAsciiNumber()) {
                            // 15:04:05 MST-0700 2006
                            p.setStateTime(TimeState.timeWsAlphaZoneOffsetWsYear)
                        }else {
                            // 15:04:05 MST-0700 (GMT)
                            p.setExtra(i - 1)
                            p.setStateTime(TimeState.timeWsAlphaZoneOffsetWsExtra)
                        }

                    case TimeState.timeWsAlphaZoneOffsetWsYear =>
                        if (r.isAsciiNumber()) {
                            // 15:04:05 MST-0700 2006
                            p.setYearlen(i - p.getYeari() + 1)
                            if (p.getYearlen() == 4) {
                                p.setYear()
                            }
                        }

                    case TimeState.timeWsAMPMMaybe =>
                        if (r == r'M') {
                            // 3:04 PM
                            p.setStateTime(TimeState.timeWsAMPM)
                            p.set(i - 1, "a")
                            if (p.getHouri() == 2) {
                                p.set(p.getHouri(), "H")
                            }else if (p.getHourlen() == 1) {
                                p.set(p.getHouri(), "H")
                            }
                        }else {
                            // 3:04 PST
                            p.setStateTime(TimeState.timeWsAlpha)
                        }

                    case TimeState.timeWsOffset =>
                        match (r) {
                            case r':' =>
                                // 15:04:05 -0700
                                p.setStateTime(TimeState.timeWsOffsetColon)

                            case r' ' =>
                                // 15:04:05 -0700 2006
                                p.set(p.getOffseti(), "ZZ")
                                p.setYeari(i + 1)
                                p.setStateTime(TimeState.timeWsOffsetWs)

                            case _ => ()
                        }

                    case TimeState.timeWsOffsetWs =>
                        match (r) {
                            case r'=' =>
                                // 15:04:05 -0700 m=+0.000000001
                                if (Rune(standardDateStr[i - 1]) == r'm') {
                                    p.setExtra(i - 2)
                                    p.trimExtra()
                                    break
                                }
                            
                            case r'+' | r'-' | r'(' =>
                                // 15:04:05 -0700 (+0100)
                                p.setExtra(i -1)
                                p.setStateTime(TimeState.timeWsOffset)
                                p.trimExtra()
                                break

                            case _ => 
                                match {
                                    case r.isAsciiNumber() =>
                                        // 15:04:05 -0700 2006
                                        p.setYearlen(i - p.getYeari() + 1)
                                        if (p.getYearlen() == 4) {
                                            p.setYear()
                                        }

                                    case r.isAsciiLetter() =>
                                        // 15:04:05 -0700 MST
                                        if (p.getTzi() == 0) {
                                            p.setTzi(i)
                                        }
                                    case _ => ()
                                }
                        }

                    case TimeState.timeWsOffsetColon =>
                        if (r.isAsciiLetter()) {
                            // 15:04:05 -07:00 MST
                            p.setStateTime(TimeState.timeWsOffsetColonAlpha)
                            p.set(p.getOffseti(), "ZZZZ")
                            iterTimeRunes = true
                            break
                        }

                    case TimeState.timePeriod =>
                        match (r) {
                            case r' ' =>
                                // 15:04:05.999 -0700
                                p.setMslen(i - p.getMsi())
                                p.setStateTime(TimeState.timePeriodWs)

                            case r'+' | r'-' =>
                                // 15:04:05.999+0700
                                // 15:04:05.999-0700
                                p.setMslen(i - p.getMsi())
                                p.setOffseti(i)
                                p.setStateTime(TimeState.timePeriodOffset)

                            case _ => 
                                if (r.isLetter()) {
                                    // 15:04:05.999MST
                                    p.setMslen(i - p.getMsi())
                                    p.setStateTime(TimeState.timePeriodWsAlpha)
                                }
                        }

                    case TimeState.timePeriodOffset =>
                        if (r == r':') {
                            // 15:04:05.999-07:00
                            p.setStateTime(TimeState.timePeriodOffsetColon)
                        }

                    case TimeState.timePeriodOffsetColon =>
                        match (r) {
                            case r' ' =>
                                // 15:04:05.999-07:00 MST
                                p.set(p.getOffseti(), "ZZZZ")
                                p.setStateTime(TimeState.timePeriodOffsetColonWs)
                                p.setTzi(i + 1)

                            case _ => ()
                        }

                    case TimeState.timePeriodOffsetColonWs => 
                        ()

                    case TimeState.timePeriodWs =>
                        match (r) {
                            case r'+' | r'-' =>
                                if (p.getOffseti() == 0) {
                                    p.setOffseti(i)
                                }
                                // 15:04:05.999 -0700
                                // 15:04:05.999 +0700
                                p.setMslen(i - p.getMsi() - 1)
                                p.setStateTime(TimeState.timePeriodWsOffset)

                            case r'A' | r'P' | r'a' | r'p' =>
                                // 15:04:05.999 AM
                                // 15:04:05.999 PM
                                // 15:04:05.999 am
                                // 15:04:05.999 pm
                                p.setTzi(i)
                                p.setStateTime(TimeState.timeWsAMPMMaybe)

                            case _ =>
                                if (r.isAsciiLetter()) {
                                    // 15:04:05.999 MST
                                    p.setTzi(i)
                                    p.setStateTime(TimeState.timePeriodWsOffsetWsAlpha)
                                    iterTimeRunes = true
                                    break
                                }
                                
                        }

                    case TimeState.timePeriodWsOffset =>
                        match (r) {
                            case r':' =>
                                // 15:04:05.999 -07:00
                                p.setStateTime(TimeState.timePeriodWsOffsetColon)

                            case r' ' =>
                                // 15:04:05.999 -0700 MST
                                p.set(p.getOffseti(), "ZZ")

                            case r'+' | r'-' =>
                                // 15:04:05.999 -0700+0100
                                p.setExtra(i - 1)
                                p.trimExtra()
                                break

                            case _ =>
                                if (r.isAsciiLetter()) {
                                    // 15:04:05.999 -0700MST
                                    p.setStateTime(TimeState.timePeriodWsOffsetWsAlpha)
                                }
                        }
                    
                    case TimeState.timePeriodWsOffsetWsAlpha =>
                        if (r == r'=' && Rune(standardDateStr[i - 1]) == r'm') {
                            // 15:04:05.999 -0700 MST m=+0.000000001
                            p.setExtra(i - 2)
                            p.trimExtra()
                            break
                        }

                        // 最后接字母，表示时区
                        if (r.isAsciiLetter()) {
                            p.setStateTime(TimeState.timeWsAlpha)
                        }

                    case TimeState.timePeriodWsOffsetColon =>
                        match (r) {
                            case r' ' =>
                                // 15:04:05.999 -07:00 MST
                                p.set(p.getOffseti(), "ZZZZ")

                            case _ => 
                                if (r.isAsciiLetter()) {
                                    // 15:04:05.999 -07:00MST
                                    p.setTzi(i)
                                    p.setStateTime(TimeState.timePeriodWsOffsetColonAlpha)
                                }
                        }
                    
                    case TimeState.timePeriodWsOffsetColonAlpha =>
                        ()

                    case TimeState.timeZ =>
                        if (r.isAsciiNumber()) {
                            // 15:04:05Z07:00
                            p.setStateTime(TimeState.timeZDigit)
                        }

                    case _ => ()
                }
            }

            // 按理来说，for循环正常结束的话，最后的i值会比现在大1
            // 非正常结束的话，就不变了
            if(!iterTimeRunes){
                i += 1
            }

            // 补充处理
            match (p.getStateTime()) {
                case TimeState.timeWsAlpha =>
                    match (p.getDateStr().size - p.getTzi()) {
                        case 2 =>
                            // 2字母时区
                            p.set(p.getTzi(), "ZZ")

                        case 3 =>
                            // MST, UTC, GMT 等三字母时区
                            p.set(p.getTzi(), "ZZ")

                        case 4 =>
                            // CEST, WEST 等四字母时区
                            p.set(p.getTzi(), "ZZ")

                        case _ => ()
                    }

                case TimeState.timeWsAlphaWs =>
                    // 15:04:05 MST 2006
                    p.setYearlen(i - p.getYeari())
                    p.setYear()

                case TimeState.timeWsYear =>
                    // 15:04:05 2006
                    p.setYearlen(i - p.getYeari())
                    p.setYear()

                case TimeState.timeWsAlphaZoneOffsetWsExtra =>
                    // 15:04:05 MST-0700 (GMT)
                    p.trimExtra()

                case TimeState.timeWsAlphaZoneOffset =>
                    if (i - p.getOffseti() < 4) {
                        // 15:04:05 MST-07
                    }else {
                        // 15:04:05 MST-0700
                    }

                case TimeState.timePeriod =>
                    // 15:04:05.999
                    p.setMslen(i - p.getMsi())

                case TimeState.timeOffset =>
                    match (p.getDateStr().size - p.getOffseti()) {
                        case 0 | 1 | 2 | 4 =>
                            // 无效的时区偏移格式
                            throw Exception("TZ offset not recognized ${p.getDateStr()} near ${standardDateStr[p.getOffseti()..standardDateStr.size]} (must be 2 or 4 digits optional colon)")
                        
                        case 3 =>
                            // -07, +08 等两位数时区
                            p.set(p.getOffseti(), "Z")

                        case 5 =>
                            // -0700, +0800 等四位数时区
                            p.set(p.getOffseti(), "ZZ")

                        case 7 =>
                            // -070010, +080010 等六位数时区
                            p.set(p.getOffseti(), "ZZZ")

                        case _ => ()
                    }

                case TimeState.timeWsOffset =>
                    // 15:04:05 -0700
                    p.set(p.getOffseti(), "ZZ")

                case TimeState.timeWsOffsetWs =>
                    if (p.getTzi() > 0) {
                        match (p.getDateStr().size - p.getTzi()) {
                            case 3 =>
                                // 15:04:05 -0700 MST
                                p.set(p.getTzi(), "")

                            case 4 =>
                                // 15:04:05 -0700 CEST
                                p.set(p.getTzi(), "")
                                
                            case _ => ()
                        }
                    }

                case TimeState.timeWsOffsetColon =>
                    // 15:04:05 -07:00
                    p.set(p.getOffseti(), "ZZZZ")
                
                case TimeState.timeOffsetColon =>
                    // 15:04:05-07:00
                    p.set(p.getOffseti(), "ZZZZ")

                case TimeState.timePeriodOffset =>
                    // 15:04:05.999-0700
                    p.set(p.getOffseti(), "ZZ")

                case TimeState.timePeriodOffsetColon =>
                    // 15:04:05.999-07:00
                    p.set(p.getOffseti(), "ZZZZ")

                case TimeState.timePeriodWsOffsetColon =>
                    // 15:04:05.999 -07:00
                    p.set(p.getOffseti(), "ZZZZ")

                case TimeState.timePeriodWsOffsetColonAlpha =>
                    p.setTzlen(i - p.getTzi())
                    match (p.getTzlen()) {
                        case 3 =>
                            // 15:04:05.999 -07:00 MST
                            p.set(p.getTzi(), "")

                        case 4 =>
                            // 15:04:05.999 -07:00 CEST
                            p.set(p.getTzi(), "")
                            
                        case _ => ()
                    }

                case TimeState.timePeriodWsOffset =>
                    // 15:04:05.999 -0700
                    p.set(p.getOffseti(), "ZZ")
                    
                case TimeState.timePeriodWsOffsetWsAlpha =>
                    // 15:04:05.999 -0700 MST
                    p.set(p.getTzi(), "ZZ")

                case _ => ()
            }

            p.coalesceTime(i)
            
        }

        // 补充处理
        match (p.getStateDate()) {
            case DateState.dateDigit =>
                var t: DateTime = DateTime.UnixEpoch

                if (standardDateStr.size == "1499979655583057426".size) {
                    // 纳秒级时间戳
                    let nanoSecs = Util.stringToInt(standardDateStr)
                    t = DateTime.UnixEpoch + Duration.nanosecond * nanoSecs
                    
                }else if (standardDateStr.size == "1499979795437000".size) {
                    // 微秒级时间戳
                    let microSecs = Util.stringToInt(standardDateStr)
                    t = DateTime.UnixEpoch + Duration.microsecond * microSecs
                    
                }else if (standardDateStr.size == "yyyyMMddhhmmss".size) {
                    // 20060102150405 格式
                    p.setFormat("yMMdhms".toRuneArray())
                    return p
                    
                }else if (standardDateStr.size == "1332151919000".size) {
                    // 毫秒级时间戳
                    let miliSecs = Util.stringToInt(standardDateStr)
                    t = DateTime.UnixEpoch + Duration.millisecond * miliSecs
                    
                }else if (standardDateStr.size == "1332151919".size) {
                    // 秒级时间戳
                    let secs = Util.stringToInt(standardDateStr)
                    t = DateTime.UnixEpoch + Duration.second * secs
                    
                }else if (standardDateStr.size == "20140601".size) {
                    // 20140601 格式
                    p.setFormat("yMMd".toRuneArray())
                    return p
                    
                }else if (standardDateStr.size <= 4) {
                    throw Exception("unrecognized format, too short ${standardDateStr}")
                }

                if (t != DateTime.UnixEpoch) {
                    if (loc == TimeZone.UTC) {
                        p.setT(t)
                        return p
                    }
                    // 转换时区
                    let newZone = DateTime.of(
                        year:t.year, 
                        month:t.month, 
                        dayOfMonth:t.dayOfMonth, 
                        hour:t.hour, 
                        minute:t.minute, 
                        second:t.second, 
                        nanosecond:t.nanosecond,
                        timeZone: loc
                    )
                    p.setT(newZone)
                    return p
                }
            
            case DateState.dateDigitSt =>
                // 060102 格式
                return p

            case DateState.dateYearDash =>
                // 2006-01 格式
                return p

            case DateState.dateYearDashDash =>
                // 2006-01-02 格式
                return p

            case DateState.dateYearDashDashOffset =>
                match (p.getDateStr().size - p.getOffseti()) {
                    case 5 =>
                        // 2006-01-02-0700
                        p.set(p.getOffseti(), "ZZ")

                    case 6 =>
                        // 2006-01-02-07:00
                        p.set(p.getOffseti(), "ZZZZ")

                    case _ => ()
                }
                return p

            case DateState.dateYearDashAlphaDash =>
                // 2006-Jan-02 格式
                p.setDaylen(i - p.getDayi())
                p.setDay()
                return p

            case DateState.dateYearDashDashWs =>
                // 2006-01-02 15:04:05 格式
                return p

            case DateState.dateYearDashDashT =>
                // 2006-01-02T15:04:05 格式
                return p

            case DateState.dateDigitDashAlphaDash =>
                // 13-Feb-03 格式
                let length = p.getDateStr().size - (p.getMoi() + p.getMolen() + 1)
                if (length == 4) {
                    p.setYearlen(4)
                    p.set(p.getYeari(), "y")
                    p.setDayi(0)
                    p.setDaylen(p.getPart1Len())
                    p.setDay()
                }else if (length == 2) {
                    p.setAmbiguousMD(true)
                    p.setYearlen(2)
                    p.set(p.getYeari(), "yy")
                    p.setDayi(0)
                    p.setDaylen(p.getPart1Len())
                    p.setDay()
                }
                return p

            case DateState.dateDigitDot =>
                // 2014.05 格式
                p.setMolen(i - p.getMoi())
                p.setMonth()
                return p

            case DateState.dateDigitDotDot =>
                // 2014.05.26 格式
                return p

            case DateState.dateDigitWsMoYear =>
                // 12 Feb 2006 格式
                return p

            case DateState.dateDigitWsMolong =>
                if (p.getDaylen() == 2) {
                    // 02 January 2006 格式
                    p.setFormat("d MMMM y".toRuneArray())
                    return p
                }
                // 2 January 2006 格式
                p.setFormat("d MMMM y".toRuneArray())
                return p

            case DateState.dateAlphaWsMonth =>
                // January 02 2006 格式
                return p

            case DateState.dateAlphaWsMonthMore =>
                // January 02, 2006 格式
                return p

            case DateState.dateAlphaWsDigitMoreWs =>
                // Jan 02, 2006 格式
                p.setYearlen(i - p.getYeari())
                p.setYear()
                return p

            case DateState.dateAlphaWsDigitMoreWsYear =>
                // Jan 02, 2006 15:04:05 格式
                return p

            case DateState.dateAlphaWsAlpha =>
                // Mon Jan 02 格式
                return p

            case DateState.dateAlphaWsDigit =>
                // Jan 02 格式
                return p

            case DateState.dateAlphaWsDigitYearmaybe =>
                // Jan 02 2006 格式
                return p

            case DateState.dateDigitSlash =>
                // 03/31/2005 格式
                return p

            case DateState.dateDigitSlashAlpha =>
                // 08/May/2005 格式
                return p

            case DateState.dateDigitYearSlash =>
                // 2014/07/10 格式
                return p

            case DateState.dateDigitColon =>
                // 15:04:05 格式
                return p
            
            case DateState.dateDigitChineseYear =>
                // 2006年01月02日 格式
                p.setFormat("2006年01月02日".toRuneArray())
                return p

            case DateState.dateDigitChineseYearWs =>
                // 2006年01月02日 15:04:05 格式
                p.setFormat("2006年01月02日 15:04:05".toRuneArray())
                return p

            case DateState.dateWeekdayComma =>
                // Monday, 02 Jan 2006 格式
                return p

            case DateState.dateWeekdayAbbrevComma =>
                // Mon, 02 Jan 2006 格式
                return p

            case _ => ()
        }

        throw ExceptionUnknown(dateStr)
    }

    /**
     * 对日期字符串进行预处理
     * 处理各种特殊格式和标准化字符串
     * 
     * 主要进行以下处理：
     * 1. 将字母转换为小写
     * 2. 处理特殊的月份缩写（如"Sept."）
     * 3. 处理时区格式（如"UTC-05:00"）
     * 4. 处理星期全称（转换为缩写）
     * 5. 将"Z"时区标识符转换为"UTC"
     * 
     * @param str 原始日期字符串
     * @return 处理后的标准化日期字符串
     */
    private func dateStrPretreatment(str: String): String{

        // 处理月份
        var result = Matcher(Regex("sept[ .]", RegexOption().ignoreCase()), str).replaceAll("sep ")
        
        // 处理形如UTC-05的字符串
        var zone = ""
        for(timeZone in timeZones){
            if (result.contains(timeZone)){
                zone = timeZone
                break
            }
        }
        
        if (zone != "") {
            // 修改正则表达式，只匹配2位数的时区格式
            var pattern = zone + "[+-]\\d{2}$|" + zone + "[+-]\\d{2}(?=\\s)"
            var regex = Regex(pattern)
            var matcher = Matcher(regex, result)
            
            match (matcher.find()) {
                case Some(matchData) => 
                    // 获取匹配位置信息
                    var pos = matchData.matchPosition()
                    var matchStart = pos.start
                    var matchEnd = pos.end
                    
                    // 构建新的字符串，使用字符串切片操作
                    var matchStr = matchData.matchStr()
                    
                    // 前半部分 + 匹配内容 + ":00" + 后半部分
                    result = result[0..matchStart] + matchStr + ":00" + result[matchEnd..result.size]
                    
                case None => ()
            }
        }

        // 处理开头是完整星期的字符串
        for (day in daysFull){
            if (result.contains(day)){
                // 形如 Monday, 02 Jan 2006
                // 替换为 Mon, 02 Jan 2006
                result = result.replace(day, daysFullShort[day])
            }
        }

        // 将"Z"替换为"UTC"
        result = Matcher(Regex("(?<=\\d)Z(?=\\s|$)"), result).replaceAll(" UTC")
        return result
    }
}