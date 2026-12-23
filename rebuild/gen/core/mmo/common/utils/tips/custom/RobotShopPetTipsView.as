// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips.custom
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import mmo.common.DisplayUtil;
   import mmo.common.helper.ActUtil;
   import mmo.interfaces.pet.peticon.PetIconContainer;
   import mmo.interfaces.pet.peticon.PetIconType;
   import mmo.interfaces.tips.ITips;
   
   public class RobotShopPetTipsView extends Sprite implements ITips
   {
      
      private const TotalItem:int = 30;
      
      private var _res:Sprite;
      
      public function RobotShopPetTipsView()
      {
         super();
      }
      
      public function callBack(param1:Object, param2:Sprite = null) : void
      {
         this._res = param2;
         this.addChild(this._res);
         var _loc3_:Array = param1["data"];
         if(_loc3_ == null)
         {
            _loc3_ = [];
         }
         this.onChangeUpdateFun(_loc3_);
      }
      
      private function onChangeUpdateFun(param1:Array) : void
      {
         var _loc4_:MovieClip = null;
         var _loc2_:int = int(param1.length);
         var _loc3_:int = 0;
         while(_loc3_ < this.TotalItem)
         {
            _loc4_ = this._res.getChildByName("item_" + _loc3_) as MovieClip;
            if(_loc4_)
            {
               if(_loc3_ >= _loc2_)
               {
                  _loc4_.visible = false;
               }
               else
               {
                  _loc4_.visible = true;
                  this.initItem(_loc4_,param1[_loc3_]);
               }
            }
            _loc3_++;
         }
      }
      
      private function initItem(param1:MovieClip, param2:int) : void
      {
         if(!param1 || param2 <= 0)
         {
            return;
         }
         var _loc3_:MovieClip = param1["mcCon"];
         DisplayUtil.clearContainer(_loc3_);
         _loc3_.addChild(new PetIconContainer(param2,PetIconType.FANG,0,0));
         if(ActUtil.petDictionaryDataService.getDataItemByRaceId(param2) != null)
         {
            ActUtil.setText(param1["txtName"],ActUtil.petDictionaryDataService.getDataItemByRaceId(param2).orgName);
         }
         else
         {
            ActUtil.setText(param1["txtName"],"未知名字");
         }
      }
   }
}

