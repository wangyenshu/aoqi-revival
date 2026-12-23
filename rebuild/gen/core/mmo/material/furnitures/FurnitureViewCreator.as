// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.furnitures
{
   import flash.display.DisplayObject;
   import flash.utils.getDefinitionByName;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.loader.scheduler.ResPriority;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.material.ViewCreatorBase;
   
   public class FurnitureViewCreator extends ViewCreatorBase
   {
      
      private static const sketchClass:String = "mmo.furniture.b#id#_B";
      
      private static const furnitureUrlPrefix:String = "furniture/b";
      
      private static const viewClass:String = "mmo.furniture.b#id#_C";
      
      public function FurnitureViewCreator()
      {
         super(MaterialTypes.FURNITURE);
      }
      
      override public function getClassName(param1:int) : String
      {
         return sketchClass.replace("#id#",this.getFormatedId(param1));
      }
      
      override public function getFileName(param1:int) : String
      {
         return this.getFurnitureUrl(param1);
      }
      
      public function getViewInScene(param1:int, param2:Function = null, param3:* = null) : DisplayObject
      {
         var onGetViewInSceneRes:Function;
         var id:int = param1;
         var callback:Function = param2;
         var thisObject:* = param3;
         var className:String = viewClass.replace("#id#",this.getFormatedId(id));
         var view:Object = this.tryGetObject(className);
         if(view != null)
         {
            callback.apply(thisObject,[view]);
            return view as DisplayObject;
         }
         onGetViewInSceneRes = function(param1:*):void
         {
            callback.apply(thisObject,[param1]);
         };
         ResScheduler.getResource(this.getFurnitureUrl(id),onGetViewInSceneRes,className,null,null,ResPriority.NORMAL,false);
         return null;
      }
      
      private function tryGetObject(param1:String) : Object
      {
         var type:Class = null;
         var className:String = param1;
         try
         {
            type = getDefinitionByName(className) as Class;
            if(type != null)
            {
               return new type();
            }
            return null;
         }
         catch(er:Error)
         {
            return null;
         }
      }
      
      private function getFurnitureUrl(param1:int) : String
      {
         return furnitureUrlPrefix + this.getFormatedId(param1);
      }
      
      private function getFormatedId(param1:int) : String
      {
         var _loc2_:String = "000000";
         var _loc3_:String = param1.toString();
         return _loc2_.substr(0,_loc2_.length - _loc3_.length) + _loc3_;
      }
   }
}

