// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.initsceneobject
{
   import com.adobe.utils.StringUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.newactivity.INewActivityService;
   
   public class InitSceneHandleTypes
   {
      
      public static const CommonEvent:String = "CommonEvent";
      
      public static const TryGetService:String = "GetService";
      
      public static const ChargeActivity:String = "ChargeActivity";
      
      public static const NewActivity:String = "NewActivity";
      
      public static const GoAndAddArrow:String = "GoAndArrow";
      
      public function InitSceneHandleTypes()
      {
         super();
      }
      
      public static function hasThehandleName(param1:String) : Boolean
      {
         var _loc3_:String = null;
         var _loc2_:Array = [CommonEvent,TryGetService,ChargeActivity];
         if(StringUtil.isNullOrEmpty(param1))
         {
            return false;
         }
         for each(_loc3_ in _loc2_)
         {
            if(param1 == _loc3_)
            {
               return true;
            }
         }
         return false;
      }
      
      public static function initNewAcivity(param1:String) : void
      {
         if(StringUtil.isNullOrEmpty(param1))
         {
            return;
         }
         var _loc2_:INewActivityService = ServiceContainer.getService(INewActivityService);
         _loc2_.loadAndInitNormalActivity(param1);
      }
   }
}

