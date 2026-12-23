// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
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
      public var goodsLogoUrl:String;
      public const isDrag:int = 0;
      public var payType:int = 1000;
      public var extArg:Object;
      public var iframeObjectName:String = "payObject";
      public var iframeBgUrl:String;
      public function DirectBuyInfo()
      {
         
      }
      public function forMyself() : DirectBuyInfo
      {
         return null;
      }
      public function forDiamondsX10(param1:int, param2:Boolean = false, param3:String = "", param4:int = -1) : DirectBuyInfo
      {
         return null;
      }
      public function forNormal(param1:int, param2:String, param3:int, param4:int, param5:int = -1, param6:int = -1) : DirectBuyInfo
      {
         return null;
      }
      public function toWebObj() : Object
      {
         return null;
      }
   }
}
