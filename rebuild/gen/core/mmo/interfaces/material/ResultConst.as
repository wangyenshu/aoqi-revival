// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material
{
   public class ResultConst
   {
      
      public static var resultMap:Object;
      
      public static const SUCCESS:ResultConst = new ResultConst(1,"成功");
      
      public static const HALF_INCOME_TIME:ResultConst = new ResultConst(2,"收益减半");
      
      public static const ZERO_INCOME_TIME:ResultConst = new ResultConst(3,"0收益");
      
      public static const EXCEED_MAX_QUANTITY_UNIGNORE:ResultConst = new ResultConst(4,"超过最大拥有量");
      
      public static const EXCEED_GET_APPROACH_DAILY_LIMIT_UNIGNORE:ResultConst = new ResultConst(5,"超过来源每日限制");
      
      public static const EXCEED_GET_APPROACH_WEEKLY_LIMIT_UNIGNORE:ResultConst = new ResultConst(6,"超过来源每周限制");
      
      public static const EXCEED_GET_APPROACH_LIMIT_UNIGNORE:ResultConst = new ResultConst(7,"超过来源限制");
      
      public static const EXCEED_MAX_QUANTITY:ResultConst = new ResultConst(10,"领取失败！\n物品超过最大拥有量哦，尽快使用吧~");
      
      public static const EXCEED_DAILY_LIMIT:ResultConst = new ResultConst(11,"超过每日获得上限");
      
      public static const EXCEED_MAX_QUANTITY_AND_DAILY_LIMIT:ResultConst = new ResultConst(12,"超过最大拥有量和每日上限");
      
      public static const EXCEED_MONTH_LIMIT:ResultConst = new ResultConst(13,"超过每月获得上限");
      
      public static const EXCEED_GET_APPROACH_DAILY_LIMIT:ResultConst = new ResultConst(14,"超过来源每日限制");
      
      public static const EXCEED_GET_APPROACH_WEEKLY_LIMIT:ResultConst = new ResultConst(15,"超过来源每周限制");
      
      public static const EXCEED_GET_APPROACH_LIMIT:ResultConst = new ResultConst(16,"超过来源限制");
      
      public static const NICKNAME_CARD_EXCEED_MAX_QUANTITY:ResultConst = new ResultConst(17,"昵称卡超过最大拥有量");
      
      public static const BEYOND_WEEKLY_LIMIT:ResultConst = new ResultConst(18,"超过每周上限");
      
      public static const USER_NOT_EXIST:ResultConst = new ResultConst(20,"玩家不存在");
      
      public static const CAN_NOT_WEAR_ON_CLOTHES:ResultConst = new ResultConst(21,"不能穿戴");
      
      public static const CAN_NOT_TAKE_OFF_CLOTHES:ResultConst = new ResultConst(22,"不能脱下");
      
      public static const QUANTITY_NOT_ENOUGH:ResultConst = new ResultConst(23,"数量不足");
      
      public static const STILL_CD:ResultConst = new ResultConst(24,"物品使用CD中");
      
      public static const NOT_OPEN:ResultConst = new ResultConst(25,"物品计数未开启");
      
      public static const NOT_OWN:ResultConst = new ResultConst(26,"未拥有");
      
      public static const CURRENT_STATE_HAS_BEEN:ResultConst = new ResultConst(27,"当前状态已经是目标状态");
      
      public static const CLOTHES_IS_WEARING:ResultConst = new ResultConst(28,"衣服正穿在身上");
      
      public static const NOT_BATTLE_ITEM:ResultConst = new ResultConst(29,"不是战斗道具");
      
      public static const ONLY_VIP_CAN_BUY:ResultConst = new ResultConst(30,"只有VIP才能购买");
      
      public static const NOT_FOR_SALE:ResultConst = new ResultConst(31,"不能购买该物品");
      
      public static const NO_ENOUGH_RMB:ResultConst = new ResultConst(32,"不够钻石购买");
      
      public static const NO_ENOUGH_JINBI:ResultConst = new ResultConst(33,"不够金币购买");
      
      public static const NO_FORMULA:ResultConst = new ResultConst(34,"不存在此炼金");
      
      public static const TARGET_NOT_EXIST:ResultConst = new ResultConst(35,"目标不存在");
      
      public static const ACHIEVE_MAX_LEVEL:ResultConst = new ResultConst(36,"已经满级");
      
      public static const ACHIEVE_MAX_VALUE:ResultConst = new ResultConst(37,"已经最大值");
      
      public static const USE_NUM_WRONG:ResultConst = new ResultConst(38,"使用数量 有误");
      
      public static const CAN_NOT_SALE:ResultConst = new ResultConst(39,"该物品不能卖");
      
      public static const FAIL_NOT_FOUND_OR_SALE:ResultConst = new ResultConst(40,"物品不存在或已下架");
      
      public static const FAIL_SUM_NOT_MATCH:ResultConst = new ResultConst(41,"价格不匹配");
      
      public static const FAIL_BEYOND_DAY_LIMIT:ResultConst = new ResultConst(42,"亲爱的小奥奇，你已经超过使用钻石的每日上限，请明天再来吧！");
      
      public static const FAIL_BEYOND_MONTH_LIMIT:ResultConst = new ResultConst(43,"亲爱的小奥奇，你已经超过使用钻石的每月上限，请下个月再来吧！");
      
      public static const NOT_ENOUGH_AOBI:ResultConst = new ResultConst(44,"奥比不足");
      
      public static const BEYOND_MONTH_LIMIT:ResultConst = new ResultConst(45,"超过每月上限");
      
      public static const BEYOND_DAY_LIMIT:ResultConst = new ResultConst(46,"超过每日上限");
      
      public static const BEYOND_UPPER_LIMIT_TIME:ResultConst = new ResultConst(47,"超过兑换上限");
      
      public static const ACHIEVE_TOTAL_MAX_VALUE:ResultConst = new ResultConst(48,"已经全部最大值");
      
      public static const FARM_LEVEL_LIMIT:ResultConst = new ResultConst(49,"农场等级不足");
      
      public static const REACH_DAILY_GATHER_LIMIT:ResultConst = new ResultConst(50,"达到每日采集上限");
      
      public static const ENERGY_FULL:ResultConst = new ResultConst(51,"能量已满");
      
      public static const NO_ENOUGH_PET:ResultConst = new ResultConst(52,"没有足够的宠");
      
      public static const Not_Right_Pet:ResultConst = new ResultConst(53,"不是指定RaceId的宠");
      
      public static const VIP_LEVEL_NOT_ENOUGH:ResultConst = new ResultConst(54,"VIP等级不够哦！");
      
      public static const EXCEED_BUY_GOODS_MAX_CHANCE:ResultConst = new ResultConst(55,"此商品限购！不能买那么多个哦！");
      
      public static const PET_EXCEED_LEVEL:ResultConst = new ResultConst(58,"精灵超过等级");
      
      public static const PET_OPERATE_ERROR:ResultConst = new ResultConst(61,"精灵操作失败");
      
      public static const FORBID_SPEAK:ResultConst = new ResultConst(72,"你已被禁言");
      
      public static const CHAT_MESSAGE_EXCEED_MAX_LENGTH:ResultConst = new ResultConst(73,"文字过长");
      
      public static const INCLUDE_FORBIDDEN_WORD:ResultConst = new ResultConst(74,"你发送的内容似乎有点不太恰当");
      
      public static const NOT_IN_TEAM:ResultConst = new ResultConst(75,"不在队伍中");
      
      public static const APP_DOWN:ResultConst = new ResultConst(76,"服务暂停");
      
      public static const SEND_FAIL:ResultConst = new ResultConst(77,"发送失败");
      
      public static const OPERATION_FAIL:ResultConst = new ResultConst(78,"操作失败");
      
      public static const NOT_EXIST:ResultConst = new ResultConst(79,"不存在");
      
      public static const HAS_NOT_JOIN_FAMILY:ResultConst = new ResultConst(80,"未加入家族");
      
      public static const NOT_IN_ACTIVITY_TIME:ResultConst = new ResultConst(81,"不在活动时间");
      
      public static const UNION_PERSONAL_CONTRIBUTION_NOT_SUPPORT_DEC:ResultConst = new ResultConst(200,"个人贡献不支持扣除");
      
      public static const UNION_PERSONAL_CONTRIBUTION_EXCEED_MAX_QUANTITY:ResultConst = new ResultConst(201,"个人贡献超过最大拥有量");
      
      public static const UNION_PERSONAL_CONTRIBUTE_TOKEN_NOT_ENOUGH:ResultConst = new ResultConst(202,"个人贡献币不足");
      
      public static const UNION_PERSONAL_CONTRIBUTE_TOKEN_EXCEED_MAX_QUANTITY_AND_DAILY_LIMIT:ResultConst = new ResultConst(203,"个人贡献币超过最大拥有量和每日上限");
      
      public static const UNION_PERSONAL_CONTRIBUTE_TOKEN_EXCEED_MAX_QUANTITY:ResultConst = new ResultConst(204,"个人贡献币超过最大拥有量");
      
      public static const UNION_PERSONAL_CONTRIBUTE_TOKEN_EXCEED_DAILY_LIMIT:ResultConst = new ResultConst(205,"个人贡献币超过每日上限");
      
      public static const UNION_FINANCE_NOT_ENOUGH:ResultConst = new ResultConst(206,"联盟资金不足");
      
      public static const UNION_FINANCE_EXCEED_MAX_QUANTITY:ResultConst = new ResultConst(207,"联盟资金超过最大拥有量");
      
      public static const STAR_GOD_YELLOW_EXCEED_LIMIT:ResultConst = new ResultConst(208,"背包及收藏金色星神数量超过最大限制");
      
      public static const ADD_WITH_MAIL:ResultConst = new ResultConst(304,"通过邮件发放物品");
      
      public static const EXCEPTION:ResultConst = new ResultConst(1000,"异常情况");
      
      public static const PARAM_ERROR:ResultConst = new ResultConst(1001,"参数有误");
      
      public static const MATERIAL_NOT_EXIST:ResultConst = new ResultConst(1002,"物品不存在");
      
      public static const NOT_SUPPORT:ResultConst = new ResultConst(1003,"该物品不支持此操作");
      
      public static const CONFIG_ERROR:ResultConst = new ResultConst(1004,"配置错误");
      
      public static const SYSTEM_ERROR:ResultConst = new ResultConst(1005,"系统错误");
      
      public static const PLAYER_IS_NULL:ResultConst = new ResultConst(1006,"玩家不存在");
      
      private var _id:int;
      
      private var _desc:String;
      
      public function ResultConst(param1:int, param2:String)
      {
         super();
         this._id = param1;
         this._desc = param2;
         if(resultMap == null)
         {
            resultMap = {};
         }
         resultMap[this._id] = this;
      }
      
      public static function getResultConstById(param1:int) : ResultConst
      {
         return resultMap[param1];
      }
      
      public function get resultId() : int
      {
         return this._id;
      }
      
      public function get desc() : String
      {
         return this._desc;
      }
   }
}

