// LATER: decompiled from the live material_avatarservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.avatar.icon
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.utils.getQualifiedClassName;
   import mmo.common.DisplayUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.clothes.Clothes;
   import mmo.interfaces.material.clothes.ClothesParts;
   import mmo.interfaces.material.clothes.IClothesService;
   import mmo.loader.scheduler.ResScheduler;
   
   public class ClothesIconManager
   {
      
      private static var _instance:ClothesIconManager;
      
      private static const SKIN_PATH:String = "skinicon/";
      
      private static const CLASS_SUFFIX:String = "_A";
      
      private var _loadingList:Array;
      
      private var _clothesService:IClothesService;
      
      public function ClothesIconManager()
      {
         super();
         this._loadingList = [];
         this._clothesService = ServiceContainer.instance.getService("ClothesService") as IClothesService;
      }
      
      public static function getInstance() : ClothesIconManager
      {
         if(_instance == null)
         {
            _instance = new ClothesIconManager();
         }
         return _instance;
      }
      
      public function getIcon(param1:int, param2:int, param3:int, param4:Function) : Sprite
      {
         var _loc5_:IconData = new IconData(param1,param2,param3,param4);
         this._loadingList.push(_loc5_);
         this.loadIcon(param1);
         return _loc5_.container;
      }
      
      private function loadIcon(param1:int) : void
      {
         var _loc2_:Clothes = this._clothesService.getClothesDataById(param1);
         var _loc3_:String = SKIN_PATH + _loc2_.fileName;
         var _loc4_:ClothesParts = _loc2_.parts[0] as ClothesParts;
         var _loc5_:String = _loc4_.clothesNo + CLASS_SUFFIX;
         ResScheduler.getResource(_loc3_,this.onGetClothesIcon,_loc5_);
      }
      
      private function onGetClothesIcon(param1:DisplayObject) : void
      {
         var _loc2_:String = getQualifiedClassName(param1);
         var _loc3_:String = _loc2_;
         if(_loc2_.lastIndexOf("::") >= 0)
         {
            _loc3_ = _loc2_.substr(_loc2_.lastIndexOf("::"));
         }
         var _loc4_:String = _loc3_.substr(0,_loc3_.indexOf("_"));
         var _loc5_:int = int(this._clothesService.getClothesDataByNo(_loc4_).clothesId);
         var _loc6_:IconData = null;
         var _loc7_:int = 0;
         var _loc8_:int = int(this._loadingList.length);
         while(_loc7_ < _loc8_)
         {
            if((this._loadingList[_loc7_] as IconData).clothesId == _loc5_)
            {
               _loc6_ = this._loadingList[_loc7_] as IconData;
               this._loadingList.splice(_loc7_,1);
               break;
            }
            _loc7_++;
         }
         if(_loc6_ == null)
         {
            return;
         }
         _loc6_.container.addChild(param1);
         if(_loc6_.width > 0)
         {
            DisplayUtil.scaleDisplay(param1,_loc6_.width,_loc6_.height);
         }
         if(_loc6_.callback != null)
         {
            _loc6_.callback.apply(null,[_loc5_,_loc6_.container]);
         }
      }
   }
}

