// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.newactivity
{
   import com.adobe.utils.StringUtil;
   import mmo.common.HanziToPinyinUtil;
   import mmo.common.aoqi.helper.ClickEffectHelper;
   
   public class NewActivityConfigInfo
   {
      
      public static const LifeWorld:String = "world";
      
      public static const LifeDefault:String = "default";
      
      public static const VersionDefault:String = "default";
      
      private var _type:String;
      
      private var _file:String;
      
      private var _class:String;
      
      private var _sceneName:String;
      
      private var _activityName:String;
      
      private var _life:String;
      
      private var _surveyId:int;
      
      private var _version:String;
      
      private var _desc:String;
      
      private var _index:int;
      
      private var _matchWord:String;
      
      private var _copyLink:String;
      
      private var _link:String;
      
      private var _hookConfigureFormation:Boolean = false;
      
      public function NewActivityConfigInfo(param1:int, param2:String, param3:String, param4:String, param5:String, param6:String = "default", param7:String = "", param8:String = "", param9:String = "", param10:String = "", param11:String = null, param12:String = null, param13:Boolean = false)
      {
         super();
         this._index = param1;
         this._life = param6;
         if(param6 == null)
         {
            this._life = LifeDefault;
         }
         this._type = param2;
         this._file = param4;
         this._class = param5;
         this._sceneName = param7;
         this._activityName = param3;
         if(param8 == undefined || param8 == "")
         {
            this._surveyId = -1;
         }
         else
         {
            this._surveyId = parseInt(param8);
         }
         if(param9 == undefined || param9 == "")
         {
            this._version = NewActivityConfigInfo.VersionDefault;
         }
         else
         {
            this._version = param9;
         }
         this._desc = param10;
         this._link = param11;
         this._copyLink = param12;
         this._hookConfigureFormation = param13;
      }
      
      public function get activityName() : String
      {
         return this._activityName;
      }
      
      public function get type() : String
      {
         return this._type;
      }
      
      public function get file() : String
      {
         return this._file;
      }
      
      public function get cls() : String
      {
         return this._class;
      }
      
      public function get sceneName() : String
      {
         return this._sceneName;
      }
      
      public function get life() : String
      {
         return this._life;
      }
      
      public function get surveyId() : int
      {
         return this._surveyId;
      }
      
      public function get version() : String
      {
         return this._version;
      }
      
      public function get desc() : String
      {
         return this._desc;
      }
      
      public function get link() : String
      {
         if(StringUtil.isNullOrEmpty(this._link))
         {
            return NewActivityParamsKey.SHOW_MAIN_PANEL;
         }
         return this._link;
      }
      
      public function get hookConfigureFormation() : Boolean
      {
         return this._hookConfigureFormation;
      }
      
      public function get copyLink() : String
      {
         if(!StringUtil.isNullOrEmpty(this._copyLink))
         {
            return this._copyLink;
         }
         if(ClickEffectHelper.canHandle(this.link))
         {
            return this.link;
         }
         return "btnNewAct_" + this.activityName + "_" + this.link;
      }
      
      public function get matchWords() : String
      {
         if(StringUtil.isNullOrEmpty(this._matchWord))
         {
            this._matchWord = HanziToPinyinUtil.toPinyin(this._desc) + " " + HanziToPinyinUtil.convertString(this._desc);
         }
         return this._matchWord;
      }
      
      public function get index() : int
      {
         return this._index;
      }
      
      public function getLink(param1:Object = null) : String
      {
         if(StringUtil.isNullOrEmpty(this._link))
         {
            return NewActivityParamsKey.SHOW_MAIN_PANEL;
         }
         if(Boolean(this._link.match(/_$/)))
         {
            return this._link + param1.toString();
         }
         return this._link;
      }
   }
}

