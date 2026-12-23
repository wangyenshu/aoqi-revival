// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.dt
{
   import flash.events.TextEvent;
   import flash.text.TextField;
   import mmo.common.EventBinder;
   import mmo.common.JsProxy;
   import mmo.common.shareobject.LocalStore;
   import mmo.common.user.UserInfo;
   import mmo.config.ConfigReader;
   
   public class GodMode
   {
      
      private static const KEY:String = "x45gd5vx1sd8f";
      
      public static const STATE_OFF:Object = {
         "index":0,
         "name":"关闭"
      };
      
      public static const STATE_ON:Object = {
         "index":1,
         "name":"开启"
      };
      
      public static const STATE_ON_CUSTOM:Object = {
         "index":2,
         "name":"自定义"
      };
      
      public static const STATE_MASK_SEQ_POPUP:Object = {
         "value":1,
         "name":"进岛弹出",
         "mask":true
      };
      
      public static const STATE_MASK_WORLD_ACTIVITY:Object = {
         "value":2,
         "name":"进岛活动",
         "mask":true
      };
      
      public static const STATE_MASK_HUD:Object = {
         "value":4,
         "name":"HUD",
         "mask":true
      };
      
      public static const STATE_MASK_SCENE_OBJECT:Object = {
         "value":8,
         "name":"场景物件",
         "mask":true
      };
      
      public static const STATE_MASK_RANDOM_SCENE:Object = {
         "value":16,
         "name":"随机场景",
         "mask":true
      };
      
      private static const STATES:Array = [STATE_OFF,STATE_ON,STATE_ON_CUSTOM];
      
      private static const STATE_MARKS:Array = [STATE_MASK_SEQ_POPUP,STATE_MASK_WORLD_ACTIVITY,STATE_MASK_HUD,STATE_MASK_SCENE_OBJECT,STATE_MASK_RANDOM_SCENE];
      
      private static var sState:Object = null;
      
      private static var sMask:Uint = null;
      
      private static var sLockFromUrl:Boolean = false;
      
      public function GodMode()
      {
         super();
      }
      
      public static function isThat(param1:Object) : Boolean
      {
         if(!(param1 != null && param1.hasOwnProperty("mask")))
         {
            return param1 === sState;
         }
         switch(sState)
         {
            case STATE_ON:
               return true;
            case STATE_ON_CUSTOM:
               return sMask == null ? false : sMask.justMatch(param1["value"]);
            default:
               return false;
         }
      }
      
      public static function isOn() : Boolean
      {
         return sState != null && sState != STATE_OFF;
      }
      
      public static function initFromLoginDebugServer() : void
      {
         initS();
      }
      
      public static function createSwitchTextField(param1:Number = 0, param2:Number = 0) : TextField
      {
         var txt:TextField = null;
         var x:Number = param1;
         var y:Number = param2;
         initS();
         txt = new TextField();
         txt.x = x;
         txt.y = y;
         txt.selectable = false;
         txt.width = 290;
         txt.height = 60;
         txt.textColor = 16777215;
         txt.multiline = true;
         renderHtmlText(txt);
         new EventBinder(txt).bind(txt,TextEvent.LINK,function(param1:TextEvent):*
         {
            var _loc2_:int = 0;
            var _loc3_:int = 0;
            if(sLockFromUrl)
            {
               return;
            }
            if(param1.text === KEY)
            {
               _loc2_ = sState["index"] + 1;
               if(_loc2_ >= STATES.length)
               {
                  _loc2_ = 0;
               }
               sState = STATES[_loc2_];
            }
            else if(param1.text.indexOf("mark_") == 0)
            {
               _loc2_ = parseInt(param1.text.replace("mark_",""));
               _loc3_ = int(STATE_MARKS[_loc2_]["value"]);
               if(sMask.justMatch(_loc3_))
               {
                  sMask = new Uint(sMask.value & ~_loc3_);
               }
               else
               {
                  sMask = new Uint(sMask.value & ~_loc3_ | _loc3_);
               }
            }
            renderHtmlText(txt);
            saveS();
         });
         return txt;
      }
      
      private static function renderHtmlText(param1:TextField) : void
      {
         var _loc3_:int = 0;
         var _loc2_:String = "<a href=\"event:" + KEY + "\"><u>上帝模式：" + sState["name"] + "</u></a>";
         if(sLockFromUrl)
         {
            _loc2_ += "（已由地址栏参数锁定）";
         }
         if(sState === STATE_ON_CUSTOM)
         {
            _loc2_ += "<br>";
            _loc3_ = 0;
            while(_loc3_ < STATE_MARKS.length)
            {
               _loc2_ += "<a href=\"event:mark_" + _loc3_ + "\"><u>" + STATE_MARKS[_loc3_]["name"] + "：" + (sMask.justMatch(STATE_MARKS[_loc3_]["value"]) ? "屏蔽" : "开启") + "</u></a>" + (_loc3_ % 3 == 2 ? "<br>" : "&nbsp;&nbsp;&nbsp;&nbsp;");
               _loc3_++;
            }
         }
         param1.htmlText = _loc2_;
      }
      
      private static function saveS() : void
      {
         LocalStore.setValue(KEY,(0 | sState["index"] << 16 | sMask.value).toString(),UserInfo.userName);
      }
      
      private static function initS() : void
      {
         var _loc1_:Object = null;
         var _loc2_:int = 0;
         if(!ConfigReader.instance.debug)
         {
            return;
         }
         if(sState == null)
         {
            _loc1_ = JsProxy.getValue("getQS",null,"godMod");
            if(_loc1_ == null)
            {
               _loc1_ = LocalStore.getValue(KEY,UserInfo.userName);
            }
            else
            {
               sLockFromUrl = true;
            }
            if(_loc1_ == null)
            {
               sState = STATE_OFF;
               sMask = new Uint(0);
            }
            else
            {
               _loc2_ = parseInt(_loc1_.toString());
               if(isNaN(_loc2_))
               {
                  sState = STATE_OFF;
                  sMask = new Uint(0);
               }
               else
               {
                  sState = STATES[_loc2_ >>> 16 & 3];
                  sMask = new Uint(_loc2_ & 0xFFFF);
               }
            }
         }
      }
   }
}

