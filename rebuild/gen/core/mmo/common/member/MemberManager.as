// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.member
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.utils.getDefinitionByName;
   import mmo.loader.scheduler.ResScheduler;
   
   public class MemberManager
   {
      
      private static var _instance:MemberManager;
      
      private static const FILE_URL:String = "library_res/common_res_membericon";
      
      private static const ICON_CLASS:String = "mmo.common.member.MemberIcon";
      
      private static const FILTER_CLASS:String = "mmo.common.member.TextFilter";
      
      public function MemberManager()
      {
         super();
      }
      
      public static function get instance() : MemberManager
      {
         if(_instance == null)
         {
            _instance = new MemberManager();
         }
         return _instance;
      }
      
      public static function getMemberIcon(param1:Function) : void
      {
         var cl:Class = null;
         var callback:Function = param1;
         var domain:ApplicationDomain = ApplicationDomain.currentDomain;
         if(domain.hasDefinition(ICON_CLASS))
         {
            cl = getDefinitionByName(ICON_CLASS) as Class;
            callback.apply(null,[new cl() as DisplayObject]);
         }
         else
         {
            ResScheduler.getResource(FILE_URL,function(param1:DisplayObject):void
            {
               callback.apply(null,[param1]);
            },ICON_CLASS);
         }
      }
      
      public static function addMemberIcon(param1:TextField, param2:Function, param3:Boolean = true) : void
      {
         var textfield:TextField = param1;
         var callBack:Function = param2;
         var isAddIcon:Boolean = param3;
         getMemberIcon(function(param1:DisplayObject):*
         {
            handleAddMemberIcon(textfield,param1,isAddIcon);
            callBack.apply(null,[textfield.parent]);
         });
      }
      
      public static function changeMemberTextfield(param1:TextField) : void
      {
         var cl:Class = null;
         var textfield:TextField = param1;
         var domain:ApplicationDomain = ApplicationDomain.currentDomain;
         if(domain.hasDefinition(FILTER_CLASS))
         {
            cl = getDefinitionByName(FILTER_CLASS) as Class;
            onChangeTextField((new cl() as Sprite).getChildByName("txt") as TextField,textfield);
         }
         else
         {
            ResScheduler.getResource(FILE_URL,function(param1:Sprite):void
            {
               onChangeTextField(param1.getChildByName("txt") as TextField,textfield);
            },FILTER_CLASS);
         }
      }
      
      private static function onChangeTextField(param1:TextField, param2:TextField) : void
      {
         var _loc3_:TextFormat = param2.getTextFormat();
         _loc3_.color = param1.getTextFormat().color;
         param2.filters = param1.filters;
         param2.setTextFormat(_loc3_);
      }
      
      private static function handleAddMemberIcon(param1:TextField, param2:DisplayObject, param3:Boolean = true) : void
      {
         changeMemberTextfield(param1);
         if(param1.parent != null && param3)
         {
            param1.parent.addChild(param2);
            param2.x = param1.x - 20;
            param2.y = param1.y;
         }
      }
   }
}

