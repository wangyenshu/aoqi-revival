// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.component.tab
{
   import com.adobe.utils.StringUtil;
   import mmo.common.DateUtil;
   import mmo.common.utils.dt.EnumSupport;
   import mmo.interfaces.newactivity.INewActivityService;
   import mmo.play.globalfunctions.forSvc;
   
   public class AQTabDefine
   {
      
      public static const DEFAULT_ACT_TYPE:int = 0;
      
      public static const AQGComponent_ACT_TYPE:int = 1;
      
      private static const ENUM_SUPPORT:EnumSupport = new EnumSupport();
      
      private var _id:int;
      
      private var _resId:int = -1;
      
      private var _actName:String;
      
      private var _actParams:Object = null;
      
      private var _matchPanelClsName:String = null;
      
      private var _actSilent:Boolean = false;
      
      private var _isComingSoon:* = false;
      
      private var _comingSoonTips:String = "";
      
      private var _innerTabCls:Class = null;
      
      private var _innerTabClsParams:Array = null;
      
      private var _handle:* = null;
      
      private var _redPointConfigNode:*;
      
      private var _redPointKeyForClickOnce:String = "";
      
      private var _surveyId:int = -1;
      
      private var _isOnline:* = true;
      
      private var _isolated:Boolean = false;
      
      private var _actType:int = 0;
      
      private var _desc:String = null;
      
      public function AQTabDefine(param1:Object)
      {
         var _loc2_:String = null;
         super();
         ENUM_SUPPORT.check();
         if(typeof param1 === "string")
         {
            param1 = {"actName":param1};
         }
         for(_loc2_ in param1)
         {
            this["_" + _loc2_] = ENUM_SUPPORT.initField(this,param1,_loc2_);
         }
         if(this._resId < 0)
         {
            this._resId = this._id;
         }
      }
      
      public static function buildTabDefine(param1:Object) : AQTabDefine
      {
         ENUM_SUPPORT.lock = false;
         var _loc2_:AQTabDefine = new AQTabDefine(param1);
         ENUM_SUPPORT.lock = true;
         return _loc2_;
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get resId() : int
      {
         return this._resId;
      }
      
      public function get actName() : String
      {
         var _loc1_:int = 0;
         if(!StringUtil.isNullOrEmpty(this._actName))
         {
            _loc1_ = this._actName.indexOf("@");
            if(_loc1_ != -1)
            {
               return this._actName.slice(0,_loc1_);
            }
         }
         return this._actName;
      }
      
      internal function get actNameFull() : String
      {
         return this._actName;
      }
      
      internal function get flag() : String
      {
         var _loc2_:Array = null;
         var _loc1_:Array = [];
         if(this.actNameFull != null && this.actNameFull.indexOf("@") != -1)
         {
            _loc1_.push("F");
         }
         if(typeof this._isOnline === "string")
         {
            _loc2_ = (this._isOnline as String).match(/^([^-]+)(-([^-]+))?$/);
            if(_loc2_ != null)
            {
               if(!StringUtil.isNullOrEmpty(_loc2_[1]))
               {
                  _loc1_.push("b");
               }
               if(!StringUtil.isNullOrEmpty(_loc2_[3]))
               {
                  _loc1_.push("e");
               }
            }
         }
         if(_loc1_.length <= 0)
         {
            return "";
         }
         return " " + _loc1_.join("");
      }
      
      public function get actParams() : Object
      {
         return this._actParams;
      }
      
      public function get matchPanelClsName() : String
      {
         return this._matchPanelClsName;
      }
      
      public function get innerTabCls() : Class
      {
         return this._innerTabCls;
      }
      
      public function get innerTabClsParams() : Array
      {
         return this._innerTabClsParams;
      }
      
      public function get redPointConfigNode() : *
      {
         return this._redPointConfigNode;
      }
      
      public function get actSilent() : Boolean
      {
         return this._actSilent;
      }
      
      public function get handle() : *
      {
         return this._handle;
      }
      
      public function get redPointKeyForClickOnce() : String
      {
         return this._redPointKeyForClickOnce;
      }
      
      public function get isOnline() : Boolean
      {
         var _loc1_:Boolean = true;
         if(!StringUtil.isNullOrEmpty(this.actNameFull))
         {
            _loc1_ = Boolean((forSvc(INewActivityService) as INewActivityService).hasActivityConfig(this.actNameFull));
         }
         return this.validateCase(this._isOnline,"isOnline") && _loc1_;
      }
      
      public function get surveyId() : int
      {
         return this._surveyId;
      }
      
      public function get actType() : int
      {
         return this._actType;
      }
      
      public function get desc() : String
      {
         return this._desc;
      }
      
      public function get isComingSoon() : Boolean
      {
         return this.validateCase(this._isComingSoon,"isComingSoon");
      }
      
      public function get isVisible() : Boolean
      {
         return this.isOnline || this.isComingSoon;
      }
      
      public function get comingSoonTips() : String
      {
         return this._comingSoonTips;
      }
      
      public function get useDefaultComingSoon() : Boolean
      {
         return this.comingSoonTips == "";
      }
      
      private function validateCase(param1:*, param2:String) : Boolean
      {
         var _loc3_:Array = null;
         var _loc4_:String = null;
         var _loc5_:String = null;
         var _loc6_:Boolean = false;
         if(param1 is Function)
         {
            return param1();
         }
         if(typeof param1 === "string")
         {
            _loc3_ = param1.split("-");
            if(_loc3_.length == 1)
            {
               return DateUtil.isAfterTimeWithDelayClose(_loc3_[0]);
            }
            if(_loc3_.length == 2)
            {
               _loc4_ = _loc3_[0];
               _loc5_ = _loc3_[1];
               _loc6_ = true;
               _loc6_ &&= Boolean(StringUtil.isNullOrEmpty(_loc4_)) || Boolean(DateUtil.isAfterTimeWithDelayClose(_loc4_));
               return _loc6_ && (Boolean(StringUtil.isNullOrEmpty(_loc5_)) || !DateUtil.isAfterTimeWithDelayClose(_loc5_));
            }
            throw new Error(param2 + " 字段格式有误,应该形如:yyyymmdd,现在是:" + param1);
         }
         return param1;
      }
      
      public function get isolated() : Boolean
      {
         return this._isolated;
      }
   }
}

