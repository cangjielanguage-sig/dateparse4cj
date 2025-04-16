package dateparse

import std.time.*
import std.collection.*
import std.regex.*

/**
 * Parser 类负责解析各种格式的日期时间字符串
 * 这个类是日期解析的核心组件，提供了一系列方法来处理和转换日期格式
 */
public class Parser{
    private var _loc: TimeZone           // 时区信息
    private var _preferMonthFirst: Bool  // 是否优先将第一个数字解析为月份
    private var _retryAmbiguousDateWithSwap: Bool  // 当解析出错时是否尝试交换月日
    private var _ambiguousMD: Bool       // 标记月/日解析是否存在歧义
    private var _stateDate: DateState    // 日期解析的当前状态
    private var _stateTime: TimeState    // 时间解析的当前状态
    private var _format: Array<Rune>     // 格式化模板
    private var _dateStr: String         // 要解析的日期字符串
    private var _fullMonth: String       // 完整月份名称
    private var _skip: Int64             // 跳过的字符数量
    private var _extra: Int64            // 额外字符数量
    private var _part1Len: Int64         // 第一部分长度
    private var _yeari: Int64            // 年份起始索引
    private var _yearlen: Int64          // 年份长度
    private var _moi: Int64              // 月份起始索引
    private var _molen: Int64            // 月份长度
    private var _dayi: Int64             // 日期起始索引
    private var _daylen: Int64           // 日期长度
    private var _houri: Int64            // 小时起始索引
    private var _hourlen: Int64          // 小时长度
    private var _mini: Int64             // 分钟起始索引
    private var _minlen: Int64           // 分钟长度
    private var _seci: Int64             // 秒起始索引
    private var _seclen: Int64           // 秒长度
    private var _msi: Int64              // 毫秒起始索引
    private var _mslen: Int64            // 毫秒长度
    private var _offseti: Int64          // 时区偏移起始索引
    private var _offsetlen: Int64        // 时区偏移长度
    private var _tzi: Int64              // 时区名称起始索引
    private var _tzlen: Int64            // 时区名称长度
    private var _t: DateTime             // 解析结果的日期时间对象

    /**
     * 私有构造函数，初始化解析器
     * @param dateStr 要解析的日期字符串
     * @param loc 时区信息
     */
    private Parser(dateStr: String, loc: TimeZone){
        _loc = loc
        _preferMonthFirst = true
        _retryAmbiguousDateWithSwap = false
        _ambiguousMD = false
        _stateDate = DateState.dateStart
        _stateTime = TimeState.timeIgnore
        _format = dateStr.toRuneArray()
        _dateStr = dateStr
        _fullMonth = ""
        _skip = 0
        _extra = 0
        _part1Len = 0
        _yeari = 0
        _yearlen = 0
        _moi = 0
        _molen = 0
        _dayi = 0
        _daylen = 0
        _houri = 0
        _hourlen = 0
        _mini = 0
        _minlen = 0
        _seci = 0
        _seclen = 0
        _msi = 0
        _mslen = 0
        _offseti = 0
        _offsetlen = 0
        _tzi = 0
        _tzlen = 0
        _t = DateTime.UnixEpoch
    }

    /**
     * 创建新的解析器实例
     * @param dateStr 要解析的日期字符串
     * @param loc 时区信息
     * @param opts 可选的解析选项数组
     * @return 新创建的 Parser 实例
     */
    public static func newParser(dateStr: String, loc: TimeZone, opts: ?Array<ParserOption>): Parser{
        // 创建实例
        var p: Parser = Parser(dateStr, loc)

        // 修改配置
        match (opts) {
            case Some(v) => 
                for(option in v){
                    option.apply(p)
                }
            case None => ()
        }

        return p
    }

    /**
     * 获取当前时区
     * @return 当前设置的时区
     */
    public func getLoc(): ?TimeZone{
        return _loc
    }

    /**
     * 获取是否优先将第一个数字解析为月份
     * @return 优先月份标志
     */
    public func getPreferMonthFirst():Bool {
        return _preferMonthFirst
    }

    /**
     * 获取是否在解析歧义时尝试交换月日
     * @return 交换月日重试标志
     */
    public func getRetryAmbiguousDateWithSwap():Bool {
        return _retryAmbiguousDateWithSwap
    }

    /**
     * 获取月/日解析是否存在歧义
     * @return 月日歧义标志
     */
    public func getAmbiguousMD(): Bool{
        return _ambiguousMD
    }

    /**
     * 获取日期解析的当前状态
     * @return 日期状态
     */
    public func getStateDate(): DateState{
        return _stateDate
    }

    /**
     * 获取时间解析的当前状态
     * @return 时间状态
     */
    public func getStateTime(): TimeState{
        return _stateTime
    }

    /**
     * 获取格式化模板
     * @return 格式化模板字符数组
     */
    public func getFormat(): Array<Rune>{
        return _format
    }

    /**
     * 获取要解析的日期字符串
     * @return 日期字符串
     */
    public func getDateStr(): String{
        return _dateStr
    }

    /**
     * 获取完整月份名称
     * @return 完整月份名称
     */
    public func getFullMonth(): String{
        return _fullMonth
    }

    /**
     * 获取跳过的字符数量
     * @return 跳过的字符数量
     */
    public func getSkip(): Int64{
        return _skip
    }

    /**
     * 获取额外字符数量
     * @return 额外字符数量
     */
    public func getExtra(): Int64{
        return _extra
    }

    /**
     * 获取第一部分长度
     * @return 第一部分长度
     */
    public func getPart1Len(): Int64{
        return _part1Len
    }

    /**
     * 获取年份起始索引
     * @return 年份起始索引
     */
    public func getYeari(): Int64{
        return _yeari
    }

    /**
     * 获取年份长度
     * @return 年份长度
     */
    public func getYearlen(): Int64{
        return _yearlen
    }

    /**
     * 获取月份起始索引
     * @return 月份起始索引
     */
    public func getMoi(): Int64{
        return _moi
    }

    /**
     * 获取月份长度
     * @return 月份长度
     */
    public func getMolen():Int64{
        return _molen
    }

    /**
     * 获取日期起始索引
     * @return 日期起始索引
     */
    public func getDayi(): Int64{
        return _dayi
    }

    /**
     * 获取日期长度
     * @return 日期长度
     */
    public func getDaylen(): Int64{
        return _daylen
    }

    /**
     * 获取小时起始索引
     * @return 小时起始索引
     */
    public func getHouri(): Int64{
        return _houri
    }

    /**
     * 获取小时长度
     * @return 小时长度
     */
    public func getHourlen(): Int64{
        return _hourlen
    }

    /**
     * 获取分钟起始索引
     * @return 分钟起始索引
     */
    public func getMini(): Int64{
        return _mini
    }

    /**
     * 获取分钟长度
     * @return 分钟长度
     */
    public func getMinlen(): Int64{
        return _minlen
    }

    /**
     * 获取秒起始索引
     * @return 秒起始索引
     */
    public func getSeci(): Int64{
        return _seci
    }

    /**
     * 获取秒长度
     * @return 秒长度
     */
    public func getSeclen(): Int64{
        return _seclen
    }

    /**
     * 获取毫秒起始索引
     * @return 毫秒起始索引
     */
    public func getMsi(): Int64{
        return _msi
    }

    /**
     * 获取毫秒长度
     * @return 毫秒长度
     */
    public func getMslen(): Int64{
        return _mslen
    }

    /**
     * 获取时区偏移起始索引
     * @return 时区偏移起始索引
     */
    public func getOffseti(): Int64{
        return _offseti
    }

    /**
     * 获取时区偏移长度
     * @return 时区偏移长度
     */
    public func getOffsetlen(): Int64{
        return _offsetlen
    }

    /**
     * 获取时区名称起始索引
     * @return 时区名称起始索引
     */
    public func getTzi(): Int64{
        return _tzi
    }

    /**
     * 获取时区名称长度
     * @return 时区名称长度
     */
    public func getTzlen(): Int64{
        return _tzlen
    }

    /**
     * 获取解析结果的日期时间对象
     * @return 日期时间对象
     */
    public func getT(): DateTime{
        return _t
    }

    /**
     * 设置时区信息
     * @param loc 时区信息
     */
    public func setLoc(loc: TimeZone): Unit{
        _loc = loc
    }

    /**
     * 设置是否优先将第一个数字解析为月份
     * @param preferMonthFirst 优先月份标志
     */
    public func setPreferMonthFirst(preferMonthFirst: Bool):Unit {
        _preferMonthFirst = preferMonthFirst
    }

    /**
     * 设置是否在解析歧义时尝试交换月日
     * @param retryAmbiguousDateWithSwap 交换月日重试标志
     */
    public func setRetryAmbiguousDateWithSwap(retryAmbiguousDateWithSwap: Bool):Unit {
        _retryAmbiguousDateWithSwap = retryAmbiguousDateWithSwap
    }

    /**
     * 设置月/日解析是否存在歧义
     * @param ambiguousMD 月日歧义标志
     */
    public func setAmbiguousMD(ambiguousMD: Bool): Unit{
        _ambiguousMD = ambiguousMD
    }

    /**
     * 设置日期解析的当前状态
     * @param stateDate 日期状态
     */
    public func setStateDate(stateDate: DateState): Unit{
        _stateDate = stateDate
    }

    /**
     * 设置时间解析的当前状态
     * @param stateTime 时间状态
     */
    public func setStateTime(stateTime: TimeState): Unit{
        _stateTime = stateTime
    }

    /**
     * 设置格式化模板
     * @param format 格式化模板字符数组
     */
    public func setFormat(format: Array<Rune>): Unit{
        _format = format
    }

    /**
     * 设置要解析的日期字符串
     * @param dateStr 日期字符串
     */
    public func setDateStr(dateStr: String): Unit{
        _dateStr = dateStr
    }

    /**
     * 设置完整月份名称
     * @param fullMonth 完整月份名称
     */
    public func setFullMonth(fullMonth: String): Unit{
        _fullMonth = fullMonth
    }

    /**
     * 设置跳过的字符数量
     * @param skip 跳过的字符数量
     */
    public func setSkip(skip: Int64): Unit{
        _skip = skip
    }

    /**
     * 设置额外字符数量
     * @param extra 额外字符数量
     */
    public func setExtra(extra: Int64): Unit{
        _extra = extra
    }

    /**
     * 设置第一部分长度
     * @param part1Len 第一部分长度
     */
    public func setPart1Len(part1Len: Int64): Unit{
        _part1Len = part1Len
    }

    /**
     * 设置年份起始索引
     * @param yeari 年份起始索引
     */
    public func setYeari(yeari: Int64): Unit{
        _yeari = yeari
    }

    /**
     * 设置年份长度
     * @param yearlen 年份长度
     */
    public func setYearlen(yearlen: Int64): Unit{
        _yearlen = yearlen
    }

    /**
     * 设置月份起始索引
     * @param moi 月份起始索引
     */
    public func setMoi(moi: Int64): Unit{
        _moi = moi
    }

    /**
     * 设置月份长度
     * @param molen 月份长度
     */
    public func setMolen(molen: Int64):Unit{
        _molen = molen
    }

    /**
     * 设置日期起始索引
     * @param dayi 日期起始索引
     */
    public func setDayi(dayi: Int64): Unit{
        _dayi = dayi
    }

    /**
     * 设置日期长度
     * @param daylen 日期长度
     */
    public func setDaylen(daylen: Int64): Unit{
        _daylen = daylen
    }

    /**
     * 设置小时起始索引
     * @param houri 小时起始索引
     */
    public func setHouri(houri: Int64): Unit{
        _houri = houri
    }

    /**
     * 设置小时长度
     * @param hourlen 小时长度
     */
    public func setHourlen(hourlen: Int64): Unit{
        _hourlen = hourlen
    }

    /**
     * 设置分钟起始索引
     * @param mini 分钟起始索引
     */
    public func setMini(mini: Int64): Unit{
        _mini = mini
    }

    /**
     * 设置分钟长度
     * @param minlen 分钟长度
     */
    public func setMinlen(minlen: Int64): Unit{
        _minlen = minlen
    }

    /**
     * 设置秒起始索引
     * @param seci 秒起始索引
     */
    public func setSeci(seci: Int64): Unit{
        _seci = seci
    }

    /**
     * 设置秒长度
     * @param seclen 秒长度
     */
    public func setSeclen(seclen: Int64): Unit{
        _seclen = seclen
    }

    /**
     * 设置毫秒起始索引
     * @param msi 毫秒起始索引
     */
    public func setMsi(msi: Int64): Unit{
        _msi = msi
    }

    /**
     * 设置毫秒长度
     * @param mslen 毫秒长度
     */
    public func setMslen(mslen: Int64): Unit{
        _mslen = mslen
    }

    /**
     * 设置时区偏移起始索引
     * @param offseti 时区偏移起始索引
     */
    public func setOffseti(offseti: Int64): Unit{
        _offseti = offseti
    }

    /**
     * 设置时区偏移长度
     * @param offsetlen 时区偏移长度
     */
    public func setOffsetlen(offsetlen: Int64): Unit{
        _offsetlen = offsetlen
    }

    /**
     * 设置时区名称起始索引
     * @param tzi 时区名称起始索引
     */
    public func setTzi(tzi: Int64): Unit{
        _tzi = tzi
    }

    /**
     * 设置时区名称长度
     * @param tzlen 时区名称长度
     */
    public func setTzlen(tzlen: Int64): Unit{
        _tzlen = tzlen
    }

    /**
     * 设置解析结果的日期时间对象
     * @param t 日期时间对象
     */
    public func setT(t : DateTime): Unit{
        _t = t
    }

    /**
     * 检查下一个字符是否为指定字符
     * @param i 当前索引
     * @param b 要检查的字符
     * @return 如果下一个字符与指定字符相同则返回 true，否则返回 false
     */
    public func nextIs(i: Int64, b:Rune): Bool{
        if(_dateStr.size > i + 1 && Rune(_dateStr[i + 1]) == b){
            return true
        }
        return false
    }

    /**
     * 在格式化模板中设置字符串
     * 这个方法负责将日期时间的各个部分（如年、月、日等）的格式标记插入到格式模板中
     * 
     * 主要处理两种情况：
     * 1. 时区偏移格式（如"MST-0700"）- 特殊处理时区名称和偏移值的组合
     * 2. 普通格式 - 处理年月日、时分秒等标准格式
     * 
     * 对于超出指定值长度的部分，使用占位符'^'填充，后续会被移除
     * 
     * @param start 起始索引，指定在格式模板中插入的位置
     * @param val 要设置的格式标记，如"y"表示年，"M"表示月等
     */
    public func set(start: Int64, val: String): Unit{
        // 边界检查：确保起始索引有效，确保有足够空间存放格式标记
        if(start < 0 || _format.size < start + val.size){
            return
        }
        
        // 从起始位置提取一段字符串用于检测时区标识
        var formatString = ""
        if (start+5 < _format.size) {
            // 使用正则表达式构建最多6个字符的子串
            var formatBuilder = ""
            for(i in 0..6) {
                if (start+i < _format.size) {
                    formatBuilder += String(_format[start+i])
                }
            }
            formatString = formatBuilder
        }
        
        // 使用正则表达式检查是否包含已知时区标识
        var zone = ""
        if (formatString != "") {
            for(candidateZone in timeZones){
                // 使用正则匹配时区
                let regex = Regex(candidateZone)
                let matcher = regex.matcher(formatString)
                match (matcher.find()) {
                    case Some(_) => 
                        zone = candidateZone
                        break
                    case None => ()
                }
            }
        }

        // 处理特殊情况：时区后跟着偏移量的格式（如MST-0700）
        if (zone != "" && start+zone.size < _format.size && 
            (_format[start+zone.size] == r'+' || _format[start+zone.size] == r'-')) {
            
            // 1. 先替换格式部分
            for(i in 0..val.size) {
                if (i < val.size) {
                    _format[start + i] = Rune(val[i])
                }
            }
            
            // 2. 使用正则表达式匹配时区后面的所有字符（包括+/-、数字和冒号）
            var patternStr = "[A-Za-z0-9\\+\\-\\:]"
            let regex = Regex(patternStr)
            
            // 统计需要处理的字符数量
            var j = 0
            var index = j + start
            while(index < _format.size) {
                // 创建单个字符的字符串用于正则匹配
                let charStr = String([_format[index]])
                let matcher = regex.matcher(charStr)
                match (matcher.fullMatch()) {
                    case Some(_) => 
                        j += 1  // 计算当前部分的总长度
                        index = j + start
                    case None => 
                        break   // 遇到非匹配字符，结束循环
                }
            }
            
            // 3. 计算需要填充的占位符数量并填充
            var diff = j - val.size
            if (diff > 0) {
                for(i in 0..diff) {
                    _format[start + val.size + i] = r'^'
                }
            }
            
            return
        } else {
            // 处理标准格式情况
            
            // 1. 替换模板字符串
            for(i in 0..val.size) {
                if (i < val.size) {
                    _format[start + i] = Rune(val[i])
                }
            }
            
            // 2. 使用正则表达式识别原始部分的结束位置
            var letterNumberRegex = Regex("[A-Za-z0-9]")
            var j = 0
            var index = j + start
            
            while(index < _format.size) {
                // 处理特殊情况：遇到日期时间分隔符T
                if (index > 0 && _format[index] == r'T' && _format[index - 1] == r'd') {
                    break
                }
                
                // 处理特殊情况：遇到时区标识Z后跟占位符
                if (index+2 < _format.size && _format[index] == r'Z' && _format[index+1] == r'Z' && _format[index+2] == r'^') {
                    break
                }
                if (index+1 < _format.size && _format[index] == r'Z' && _format[index+1] == r'^') {
                    break
                }
                
                // 检查当前字符是否为字母或数字
                let charStr = String([_format[index]])
                let matcher = letterNumberRegex.matcher(charStr)
                match (matcher.fullMatch()) {
                    case Some(_) => 
                        j += 1  // 计算当前部分的总长度
                        index = j + start
                    case None => 
                        break   // 遇到非字母数字字符，结束循环
                }
            }
            
            // 3. 计算需要填充的占位符数量并填充
            var diff = j - val.size
            if (diff > 0) {
                for(i in 0..diff) {
                    _format[start + val.size + i] = r'^'
                }
            }
        }
    }

    /**
     * 设置月份格式
     * 根据月份长度设置相应的格式
     */
    public func setMonth(): Unit{
        if(_molen == 2){
            set(_moi, "MM")
        }else if (_molen == 1) {
            set(_moi, "M")
        }
    }

    /**
     * 设置日期格式
     * 根据日期长度设置相应的格式
     */
    public func setDay(): Unit{
        if(_daylen == 2) {
            set(_dayi, "dd")
        } else if(_daylen == 1) {
            set(_dayi, "d")
        }
    }

    /**
     * 设置年份格式
     * 根据年份长度设置相应的格式
     */
    public func setYear(): Unit{
        if(_yearlen == 2 || _yearlen == 3) {
            set(_yeari, "yy")
        } else if(_yearlen == 4) {
            set(_yeari, "y")
        }
    }

    /**
     * 合并日期部分
     * 根据当前解析状态设置年、月、日的格式
     * @param end 结束索引
     */
    public func coalesceDate(end: Int64): Unit{
        if(_yeari > 0){
            if(_yearlen == 0){
                _yearlen = end - _yeari
            }
            setYear()
        }
        if(_moi > 0  && _molen == 0){
            _molen = end - _moi
            setMonth()
        }
        if (_dayi > 0 && _daylen == 0) {
            _daylen = end - _dayi
            setDay()
        }
    }

    /**
     * 获取时间部分的调试字符串
     * @return 时间部分的调试信息
     */
    public func ts(): String{
        return "h:(${_houri}:${_hourlen}) m:(${_mini}:${_minlen}) s:(${_seci}:${_seclen})"
    }

    /**
     * 获取日期部分的调试字符串
     * @return 日期部分的调试信息
     */
    public func ds(): String{
        return "${_dateStr} d:(${_dayi}:${_daylen}) m:(${_moi},${_molen}) y:(${_yeari}:${_yearlen})"
    }

    /**
     * 合并时间部分
     * 根据当前解析状态设置时、分、秒的格式
     * @param end 结束索引
     */
    public func coalesceTime(end: Int64): Unit{
        // 处理小时部分
        if (_houri > 0) {
            // 不论小时长度是1位还是2位，都使用"H"格式
            if (_hourlen == 2) {
                set(_houri, "H")
            }else if (_hourlen == 1) {
                set(_houri, "H")
            }
        }
        // 处理分钟部分
        if (_mini > 0) {
            // 如果分钟长度未设置，根据结束索引计算长度
            if (_minlen == 0) {
                _minlen = end - _mini
            }
            // 不论分钟长度是1位还是2位，都使用"m"格式
            if (_minlen == 2) {
                set(_mini, "m")
            }else {
                set(_mini, "m")
            }
        }
        // 处理秒部分
        if (_seci > 0) {
            // 如果秒长度未设置，根据结束索引计算长度
            if (_seclen == 0) {
                _seclen = end - _seci
            }
            // 不论秒长度是1位还是2位，都使用"s"格式
            if (_seclen == 2) {
                set(_seci, "s")
            }else {
                set(_seci, "s")
            }
        }
        // 处理毫秒部分
        if(_msi > 0){
            // 创建可操作的格式数组副本
            let formatterList = ArrayList<Rune>(_format)

            // 根据毫秒长度处理格式
            if (_mslen >= 1 && _mslen <= 3) {
                // 1-3位小数表示毫秒级精度，使用一个S标记
                formatterList[_msi+0] = r'S'
                // 移除多余的字符
                for(_ in 0..(_mslen - 1)){
                    formatterList.remove(_msi+1)
                }

            }else if (_mslen >= 4 && _mslen <= 6) {
                // 4-6位小数表示微秒级精度，使用两个S标记
                formatterList[_msi+0] = r'S'
                formatterList[_msi+1] = r'S'
                // 移除多余的字符
                for(_ in 0..(_mslen - 2)){
                    formatterList.remove(_msi+2)
                }

            }else if (_mslen >= 7 && _mslen <= 9) {
                // 7-9位小数表示纳秒级精度，使用三个S标记
                formatterList[_msi+0] = r'S'
                formatterList[_msi+1] = r'S'
                formatterList[_msi+2] = r'S'
                // 移除多余的字符
                for(_ in 0..(_mslen - 3)){
                    formatterList.remove(_msi+3)
                }
            }

            // 更新格式模板
            _format = formatterList.toArray()
        }
    }

    /**
     * 处理完整月份名称
     * 在格式化模板中插入完整月份名称
     * @param month 月份名称
     */
    public func makeFullMonth(month: String): Unit{
        if (_moi == 0) {
            _format = "MMMM${String(_format[month.size.._format.size])}".toRuneArray()
        }
    }

    /**
     * 移除额外字符
     * 从格式化模板和日期字符串中移除额外的字符
     */
    public func trimExtra(): Unit{
        if (_extra > 0 && _format.size > _extra) {
            _format = _format[0.._extra]
            _dateStr = String(_dateStr.toRuneArray()[0.._extra])
        }
    }

    /**
     * 解析日期时间字符串
     * 根据当前解析状态和格式化模板解析日期时间
     * @return 解析结果的日期时间对象
     */
    public func parse(): DateTime{
        // 如果已经有解析结果，直接返回
        if(_t != DateTime.UnixEpoch){
            return _t
        }

        // 如果存在完整月份名称，在格式模板中添加对应标记
        if(_fullMonth.size > 0){
            makeFullMonth(_fullMonth)
        }

        // 处理需要跳过的字符：从格式模板和日期字符串中截取有效部分
        if(_skip > 0 && _format.size > _skip){
            // 截取跳过指定字符数后的格式模板部分
            _format = _format[_skip.._format.size]

            // 截取跳过指定字符数后的日期字符串部分
            _dateStr = String(_dateStr.toRuneArray()[_skip.._dateStr.size])
        }

        // 统一处理日期字符串，确保格式一致性
        unifyDateStr()

        // 统一处理格式模板，移除占位符并规范化格式标记
        unifyFormat()

        // 使用标准化后的格式模板和日期字符串进行解析，返回日期时间对象
        return DateTime.parse(_dateStr, String(_format))
    }

    /**
     * 统一格式化模板
     * 处理占位符、AMPM格式和时区格式，确保格式模板的一致性
     * 
     * 完成格式模板的最终清理和规范化，包括:
     * 1. 移除所有占位符(^)
     * 2. 统一 AM/PM 格式
     * 3. 统一时区格式
     */
    private func unifyFormat():Unit {

        // 步骤1: 移除所有临时占位符(^)，生成干净的格式模板
        removePlaceholder()

        // 步骤2: 统一AM/PM格式，确保12小时制格式的一致性
        _format = unifyAMPMAT(String(_format)).toRuneArray()

        // 步骤3: 统一时区格式，处理不同时区表示方式
        _format = unifyTimeZone(String(_format)).toRuneArray()
    }

    /**
     * 统一日期字符串格式
     * 对日期时间字符串进行一系列标准化处理，使其符合格式模板要求
     * 
     * 进行的处理包括:
     * 1. 统一星期几表示
     * 2. 统一月份表示
     * 3. 统一年份表示
     * 4. 统一 AM/PM 表示
     * 5. 处理小写时间格式
     * 6. 添加时区信息
     * 7. 统一偏移量格式
     * 8. 统一小数秒格式
     * 9. 统一时区表示
     * 10. 移除多余的 Z 字符
     */
    private func unifyDateStr():Unit {

        // 步骤1: 统一星期几名称表示(如Mon, Tue等)
        unifyWeek()

        // 步骤2: 统一月份名称表示(如Jan, Feb等)
        unifyMonth()

        // 步骤3: 处理年份格式，移除不必要的引号等
        unifyYear()

        // 步骤4: 统一AM/PM表示方式，如am/AM/a.m.统一为AM
        _dateStr = unifyAMPMAT(_dateStr)

        // 步骤5: 如果存在AM/PM，将小时格式从24小时制(H)转为12小时制(h)
        lowercaseH()

        // 步骤6: 处理时区信息，必要时添加时区参数
        addTimeZoneParam()

        // 步骤7: 统一时区偏移表示方式，如+0800, -07:00等
        unifyOffset()

        // 步骤8: 统一小数秒格式
        unifyFraction()

        // 步骤9: 统一时区名称表示，处理多个时区名称冲突
        _dateStr = unifyTimeZone(_dateStr)

        // 步骤10: 移除UTC时区简写字符Z，避免与其他表示冲突
        removeZ()
    }

    /**
     * 统一星期几的表示方式
     * 将各种大小写混合的星期几名称(如"MON", "moN"等)标准化为首字母大写的格式(如"Mon")
     * 确保所有星期几名称在整个应用中保持一致的格式
     */
    private func unifyWeek():Unit {
        for(day in ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]){
            _dateStr = Matcher(Regex(day, RegexOption().ignoreCase()),_dateStr).replaceAll(day)
        }
    }

    /**
     * 统一月份的表示方式
     * 将各种大小写混合的月份名称(如"JAN", "jAn"等)标准化为首字母大写的格式(如"Jan")
     * 确保所有月份名称在整个应用中保持一致的格式
     */
    private func unifyMonth(): Unit {
        for(month in ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]){
            _dateStr = Matcher(Regex(month, RegexOption().ignoreCase()),_dateStr).replaceAll(month)
        }
    }

    /**
     * 统一年份的表示方式
     * 处理年份格式，移除不必要的引号(')等特殊字符
     * 确保年份表示方式的一致性
     */
    private func unifyYear(): Unit {
        _dateStr = Matcher(Regex("'", RegexOption().ignoreCase()),_dateStr).replaceAll("")
    }

    /**
     * 统一上午/下午标记的表示方式
     * 将 am/pm/at 等不同表示方式标准化为 AM/PM/AT 格式
     * 
     * 确保时间标记的一致性，例如：
     * - "am" 转换为 "AM"
     * - "pm" 转换为 "PM"
     * - "at" 转换为 "AT"
     * 
     * @param str 需要处理的字符串
     * @return 处理后的标准化字符串
     */
    private func unifyAMPMAT(str: String): String {
        var tempStr = str
        for(item in ["AM", "PM", "AT"]){
            tempStr = Matcher(Regex(item, RegexOption().ignoreCase()),tempStr).replaceAll(item)
        }
        return tempStr
    }

    /**
     * 统一小数秒的表示方式
     * 处理毫秒、微秒、纳秒等小数部分，确保格式一致
     * 
     * 主要功能：
     * 1. 查找日期字符串中的小数点(表示小数秒)
     * 2. 根据小数位数的长度进行标准化处理：
     *    - 1-3位：保证精确到毫秒(补零到3位)
     *    - 4-6位：保证精确到微秒(补零到6位)
     *    - 7-9位：保证精确到纳秒(补零到9位)
     */
    private func unifyFraction():Unit{
       // 使用正则表达式匹配时间小数秒部分 - 冒号后跟1-2个数字，然后是小数点和任意数字
        let matcher = Matcher(Regex(":(\\d{1,2})\\.(\\d+)", RegexOption().ignoreCase()),_dateStr)
    
        match (matcher.find()) {
            case Some(matchData) => 
                // 找到匹配项
                // 获取小数点位置
                let position = matchData.matchPosition()
                let dotIndex = position.start + matchData.matchStr(1).size + 1 // +1是冒号到小数点的偏移
                
                // 获取小数部分
                let fractionPart = matchData.matchStr(2)
                let length = fractionPart.size
                
                // 根据小数位长度确定需要补充的零数量
                var targetLength = 0
                if (length >= 1 && length <= 2) {
                    targetLength = 3  // 补足到3位(毫秒)
                } else if (length >= 4 && length <= 5) {
                    targetLength = 6  // 补足到6位(微秒)
                } else if (length >= 7 && length <= 8) {
                    targetLength = 9  // 补足到9位(纳秒)
                } else {
                    // 长度为3,6,9时不需要补零，或其他情况
                    targetLength = length
                }
                
                // 如果需要补零
                if (targetLength > length) {
                    // 计算需要补充的零数量
                    let diff = targetLength - length
                    
                    // 构建补充后的字符串
                    let beforeDot = _dateStr[0..dotIndex+1] // 包括小数点
                    let fraction = fractionPart
                    let afterFraction = _dateStr[dotIndex+1+length.._dateStr.size]
                    
                    // 生成需要的零
                    var zeros = ""
                    for (_ in 0..diff) {
                        zeros = zeros + "0"
                    }
                    
                    // 更新字符串
                    _dateStr = beforeDot + fraction + zeros + afterFraction
                }
                
            case None => ()
                // 没有找到匹配项，不需要处理
        }
    }

    /**
     * 统一时区的表示方式
     * 处理各种时区格式，确保时区表示的一致性
     * 
     * 主要功能：
     * 1. 确保只保留一个GMT标识(删除重复的GMT)
     * 2. 删除除第一个时区外的其他时区标识
     * 3. 标准化时区表示方式
     * 
     * @param str 需要处理的包含时区信息的字符串
     * @return 处理后的标准化字符串
     */
    private func unifyTimeZone(str: String): String {

        var result = str
    
        // 第一步：处理多个GMT的情况
        let gmtRegex = Regex("GMT")
        let matcher = gmtRegex.matcher(result)
        
        // 检查是否有多个GMT出现
        match (matcher.findAll()) {
            case Some(matches) =>
                if (matches.size > 1) {
                    // 找到第一个GMT的位置
                    let firstGmtPos = matches[0].matchPosition().start
                    
                    // 创建一个新的字符串，保留第一个GMT，删除其他GMT
                    var newResult = result[0..firstGmtPos + 3] // 保留到第一个GMT结束
                    newResult += result[firstGmtPos + 3..].replace("GMT", "") // 删除后面的GMT
                    result = newResult
                }
            case None => ()
        }
        
        // 第二步：处理除GMT外的其他时区标识
        // 创建一个组合的正则表达式来匹配所有已知时区（除GMT外）
        var zonePattern = ""
        var first = true
        for (zone in timeZones) {
            if (zone != "GMT") {
                if (!first) {
                    zonePattern += "|"
                }
                zonePattern += zone
                first = false
            }
        }
        
        if (zonePattern != "") {
            // 创建时区匹配正则表达式
            let zoneRegex = Regex(zonePattern)
            let zoneMatcher = zoneRegex.matcher(result)
            
            // 找到第一个时区标识
            match (zoneMatcher.find()) {
                case Some(v) =>
                    // 获取匹配的时区
                    let matchedZone = v.matchStr()
                    
                    // 如果找到了时区标识，从字符串中删除它
                    // 注意：在实际应用中，可能需要保留这个时区而删除其他时区
                    result = result.replace(matchedZone, "")
                case None => ()
            }
        }
        
        return result
    }

    /**
     * 统一时区偏移的表示方式
     * 处理 +0800、-07:00 等各种偏移格式，转换为标准 GMT 偏移格式
     * 
     * 主要功能：
     * 1. 检测偏移量格式(如+0800、-07:00)
     * 2. 根据是否存在时区信息，结合偏移量生成标准GMT偏移格式
     * 3. 处理冒号格式(+08:00)和无冒号格式(+0800)
     * 4. 在偏移量前添加GMT前缀
     */
    private func unifyOffset():Unit {

        // 查找字符串中是否包含时区标识符
        var zone: String = ""
        var zoneIndex = 0
        for(currentZone in timeZones){
            if(_dateStr.contains(currentZone)){
                zone = currentZone
                zoneIndex = _dateStr.indexOf(currentZone).getOrThrow()
                break
            }
        }

        // 结合之前识别的偏移量位置(_offseti)处理时区偏移量
        if (_offseti != 0) {
            // 存在偏移量，需要额外处理

            // 计算偏移量数字部分的长度
            var length = 0
            var offset = _offseti + 1  // 跳过+/-符号
            while(offset < _dateStr.size && _dateStr[offset].isAsciiNumber()){
                length += 1
                offset += 1
            }

            if (length != 0 && (offset >= _dateStr.size || _dateStr[offset] != b':')) {
                // 处理无冒号格式的偏移量，如 +0800

                let runeList = ArrayList<Rune>(_dateStr.toRuneArray())
                // 根据偏移量长度，插入冒号使其符合标准格式
                if (length == 4) {
                    // 对于4位数偏移量(如+0800)，在小时和分钟之间插入冒号
                    runeList.insert(_offseti + 3, r':')
                    length += 1
                }else if (length == 6) {
                    // 对于6位数偏移量(如+080000)，在小时、分钟和秒之间插入冒号
                    runeList.insert(_offseti + 3, r':')
                    runeList.insert(_offseti + 6, r':')
                    length += 2
                }

                if (zone != "") {
                    // 存在时区信息，需要根据时区和偏移量获取标准的GMT偏移表示

                    // 获取基于当前时区和偏移量的标准GMT偏移表示
                    let gmtOffsetValue = getGMTOffset(zone, String(runeList[_offseti.._offseti + length + 1]))

                    // 用标准GMT偏移表示替换原始偏移量
                    var addition = 0
                    for(c in gmtOffsetValue){
                        runeList.set(_offseti + addition, Rune(c))
                        addition += 1
                    }

                    // 在偏移量前插入GMT前缀
                    runeList.insert(_offseti, r'T')
                    runeList.insert(_offseti, r'M')
                    runeList.insert(_offseti, r'G')
                    _dateStr = String(runeList)

                }else {
                    // 不存在时区信息（默认的是UTC），直接在偏移量前添加GMT前缀
                    runeList.insert(_offseti, r'T')
                    runeList.insert(_offseti, r'M')
                    runeList.insert(_offseti, r'G')
                    _dateStr = String(runeList)
                }
            }else if (_dateStr[offset] == b':') {
                // 处理带冒号格式的偏移量，如 +08:00
                
                // 重新计算包含冒号的偏移量长度
                length = 0
                offset = _offseti + 1
                while(offset < _dateStr.size && (_dateStr[offset].isAsciiNumber() || _dateStr[offset] == b':')){
                    length += 1
                    offset += 1
                }

                let runeList = ArrayList<Rune>(_dateStr.toRuneArray())

                if (zone != "") {
                    // 存在时区信息，需要额外处理
                    
                    // 获取基于当前时区和偏移量的标准GMT偏移表示
                    let gmtOffsetValue = getGMTOffset(zone, String(runeList[_offseti.._offseti + length + 1]))

                    // 用标准GMT偏移表示替换原始偏移量
                    var addition = 0
                    for(c in gmtOffsetValue){
                        runeList.set(_offseti + addition, Rune(c))
                        addition += 1
                    }

                    // 在偏移量前插入GMT前缀
                    runeList.insert(_offseti, r'T')
                    runeList.insert(_offseti, r'M')
                    runeList.insert(_offseti, r'G')
                    _dateStr = String(runeList)

                }else {
                    // 不存在时区信息，直接在偏移量前添加GMT前缀
                    runeList.insert(_offseti, r'T')
                    runeList.insert(_offseti, r'M')
                    runeList.insert(_offseti, r'G')
                    _dateStr = String(runeList)
                }
            }
        }else {
            // 不存在偏移量但可能存在时区标识符，需要处理

            if (zone != "") {
                // 存在时区信息，根据时区生成标准GMT偏移表示
                // 使用默认+00:00作为基础偏移量
                let gmtOffsetValue = getGMTOffset(zone, "+00:00")

                // 处理原时区标识符：先删除原有时区
                let dateStrList = ArrayList<Rune>(_dateStr.toRuneArray())
                for(_ in 0..zone.size){
                    dateStrList.remove(zoneIndex)
                }

                // 从后向前插入GMT偏移表示，确保顺序正确
                var counter = gmtOffsetValue.size - 1
                while(counter >= 0){
                    dateStrList.insert(zoneIndex, Rune(gmtOffsetValue[counter]))
                    counter -= 1
                }

                // 最后在偏移量前添加GMT前缀
                dateStrList.insert(zoneIndex, r'T')
                dateStrList.insert(zoneIndex, r'M')
                dateStrList.insert(zoneIndex, r'G')
                _dateStr = String(dateStrList)
            }
        }
    }

    /**
     * 添加时区参数
     * 在日期字符串中添加适当的时区信息，确保时区正确显示
     * 
     * 主要功能：
     * 1. 检查日期字符串是否已包含时区信息
     * 2. 如果没有时区信息，则根据解析器的时区设置添加
     * 3. 处理本地时区和UTC时区的特殊情况
     * 4. 更新格式模板以匹配添加的时区信息
     */
    private func addTimeZoneParam():Unit {
        // 使用正则表达式检查是否包含任何已知时区
        var zonePattern = ""
        var first = true
        for (zone in timeZones) {
            if (!first) {
                zonePattern += "|"
            }
            zonePattern += zone
            first = false
        }
        let matcher = Matcher(Regex(zonePattern), _dateStr)
        
        match (matcher.find()) {
            case None => 
                if (_loc != TimeZone.Local) {
                    if (_offseti != 0) {
                        _dateStr = _dateStr + _loc.toString()
                    } else {
                        _dateStr = _dateStr + " " + _loc.toString()
                        _format = (String(_format) + " ZZ").toRuneArray()
                    }
                }
                
            case Some(_) => ()
        }
    }

    /**
     * 移除占位符
     * 删除格式字符串中的占位符(^)，生成干净的格式模板
     * 
     * 占位符通常是在格式化处理过程中临时添加的，
     * 用于保持字段长度的一致性，最终需要被清除
     * 
     * @param str 包含占位符的字符串
     * @return 移除占位符后的字符串
     */
    private func removePlaceholder(): Unit {
        _format = _format |> filter { p: Rune => p != r'^' } |> collectArray
    }

    /**
     * 获取 GMT 偏移值
     * 根据时区名称和偏移字符串计算 GMT 偏移值
     * 
     * 主要功能：
     * 1. 获取时区的标准偏移秒数
     * 2. 将偏移字符串转换为秒数
     * 3. 组合两个偏移值，生成最终的GMT偏移表示
     * 4. 根据指定长度格式化输出
     * 
     * @param zone 时区名称（如"UTC"、"MST"等）
     * @param offsetStr 偏移字符串（如"+0800"、"-07:00"等）
     * @return 计算后的 GMT 偏移字符串
     */
    private func getGMTOffset(zone: String, offsetStr: String): String{
        return match (offsetStr.size) {
            case 3 => 
                return Util.secondsToOffset(Util.offsetToSeconds(offsetStr) + Util.offsetToSeconds(timeZoneOffset[zone]), 1)
            case 6 => 
                return Util.secondsToOffset(Util.offsetToSeconds(offsetStr) + Util.offsetToSeconds(timeZoneOffset[zone]), 2)
            case 9 => 
                return Util.secondsToOffset(Util.offsetToSeconds(offsetStr) + Util.offsetToSeconds(timeZoneOffset[zone]), 3)
            case _ => 
                return Util.secondsToOffset(Util.offsetToSeconds(offsetStr) + Util.offsetToSeconds(timeZoneOffset[zone]), 0)
        }
    }

    /**
     * 处理小时格式以适应 AM/PM
     * 当日期字符串包含 AM/PM 时，将 H 格式转换为 h 格式
     * 
     * 在12小时制（AM/PM）中，小时应使用"h"而不是"H"表示
     * 此方法检测日期字符串是否包含AM/PM，并相应调整格式
     */
    public func lowercaseH():Unit {
        if (_dateStr.contains('AM') || _dateStr.contains('PM')) {
            _format = Matcher(Regex("H"), String(_format)).replaceAll("h").toRuneArray()
        }
    }

    /**
     * 移除 Z 时区标识符
     * 从日期字符串中删除独立的 Z 字符，通常用于表示 UTC 时区
     * 
     * 在某些格式中，"Z"作为UTC时区的简写出现，
     * 但可能与其他时区表示冲突，因此需要统一处理
     */
    private func removeZ():Unit {
        _dateStr = Matcher(Regex("Z"), _dateStr).replace("")
    }

    /**
     * 检查给定字符串是否为星期几名称
     * @param alpha 要检查的字符串
     * @return 如果是星期几名称则返回 true，否则返回 false
     */
    public func isDay(alpha: String): Bool{
        for(day in days){
            if(alpha == day){
                return true
            }
        }
        return false
    }

    /**
     * 检查给定字符串是否为完整月份名称
     * @param alpha 要检查的字符串
     * @return 如果是完整月份名称则返回 true，否则返回 false
     */
    public func isMonthFull(alpha: String): Bool{
        for(month in months){
            if(alpha == month){
                return true
            }
        }
        return false
    }
}