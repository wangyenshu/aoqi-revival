// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.wealthmanager
{
   import com.adobe.crypto.MD5;
   import com.adobe.utils.StringUtil;
   import mmo.common.DateUtil;
   import mmo.common.user.UserInfo;
   import mmo.config.ConfigReader;
   
   public class DirectBuyInfo
   {
      
      public static const GT_COINS:int = 0;
      
      public static const GT_NORMAL:int = 1;
      
      public static const GT_VIP:int = 2;
      
      public var userName:String = null;
      
      public var nickName:String = null;
      
      public var qqNickName:String = null;
      
      public var goodsName:String = null;
      
      public var goodsType:int = -1;
      
      public var goodsId:int = -1;
      
      public var goodsPrice:int = -1;
      
      public var goodsNum:int = -1;
      
      public var goodsLogoUrl:String = ConfigReader.instance.homePage + "play/webcharge/diamond.png";
      
      public const isDrag:int = 0;
      
      public var payType:int = 1000;
      
      public var extArg:Object = {};
      
      public var iframeObjectName:String = "payObject";
      
      public var iframeBgUrl:String = ConfigReader.instance.homePage + "play/webcharge/bg.jpg?v=1";
      
      public function DirectBuyInfo()
      {
         super();
      }
      
      public function forMyself() : DirectBuyInfo
      {
         this.userName = UserInfo.userName;
         this.nickName = UserInfo.nickName;
         this.qqNickName = UserInfo.QQNickName;
         return this;
      }
      
      public function forDiamondsX10(param1:int, param2:Boolean = false, param3:String = "", param4:int = -1) : DirectBuyInfo
      {
         if(param1 % 10 != 0)
         {
            throw new Error("the diamonds should be multiples of 10 !, now is " + param1);
         }
         if(param2)
         {
            this.extArg.iyp = true;
         }
         if(Boolean(param3))
         {
            this.extArg.an = param3;
         }
         if(param4 != -1)
         {
            this.extArg.ci = param4;
         }
         this.goodsName = "10钻石";
         this.goodsType = DirectBuyInfo.GT_COINS;
         this.goodsId = 317;
         this.goodsPrice = 100;
         this.goodsNum = Math.ceil(param1 / 10);
         return this;
      }
      
      public function forNormal(param1:int, param2:String, param3:int, param4:int, param5:int = -1, param6:int = -1) : DirectBuyInfo
      {
         if(param5 != -1)
         {
            this.extArg.ci = param5;
         }
         if(param6 != -1)
         {
            this.extArg.bi = param6;
         }
         this.goodsName = param2;
         this.goodsType = DirectBuyInfo.GT_NORMAL;
         this.goodsId = param1;
         this.goodsPrice = param3;
         this.goodsNum = param4;
         return this;
      }
      
      public function toWebObj() : Object
      {
         var _loc1_:Boolean = !StringUtil.isNullOrEmpty(this.qqNickName);
         var _loc2_:Number = Number(DateUtil.getServerTimeInMS());
         var _loc3_:String = _loc1_ ? "gameqq" : "baitianid";
         var _loc4_:String = encodeURIComponent(this.nickName);
         var _loc5_:String = encodeURIComponent("");
         var _loc6_:String = "123!@#$145";
         return {
            "userInfo":{
               "gid":"7",
               "un":"",
               "duoduoid":this.userName,
               "tm":_loc2_,
               "op":_loc3_,
               "role":_loc4_,
               "nick":_loc5_,
               "sign":MD5.hash(this.userName + _loc2_ + _loc3_ + _loc4_ + _loc5_ + _loc6_)
            },
            "goodsName":this.goodsName,
            "goodsType":this.goodsType,
            "isDrag":this.isDrag,
            "payType":this.payType,
            "goodsId":this.goodsId,
            "goodsPrice":this.goodsPrice,
            "goodsNum":this.goodsNum,
            "goodsLogoUrl":this.goodsLogoUrl,
            "extArg":JSON.stringify(this.extArg),
            "iframeObjectName":this.iframeObjectName,
            "iframeBgUrl":this.iframeBgUrl
         };
      }
   }
}

