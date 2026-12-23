// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formation
{
   import com.adobe.utils.StringUtil;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.utils.getDefinitionByName;
   import mmo.interfaces.ServiceContainer;
   
   public class FormationImage extends Sprite
   {
      
      public var _mainPanel:Sprite;
      
      public function FormationImage(param1:int, param2:int, param3:String = "mmo.formation.FormationImage_res")
      {
         var _loc4_:Class = null;
         super();
         if(!StringUtil.isNullOrEmpty(param3))
         {
            _loc4_ = getDefinitionByName(param3) as Class;
            this._mainPanel = new _loc4_();
            this.addChild(this._mainPanel);
            this.init(param1,param2);
         }
      }
      
      public static function getFormationImage(param1:int, param2:int, param3:Sprite) : FormationImage
      {
         var _loc4_:FormationImage = new FormationImage(param1,param2,null);
         _loc4_._mainPanel = param3;
         _loc4_.init(param1,param2);
         return _loc4_;
      }
      
      private function init(param1:int, param2:int) : void
      {
         this.changeImage(param1,param2);
      }
      
      public function changeImage(param1:int, param2:int) : void
      {
         var _loc8_:MovieClip = null;
         var _loc9_:int = 0;
         var _loc10_:MovieClip = null;
         var _loc3_:IFormationService = ServiceContainer.getService(IFormationService) as IFormationService;
         var _loc4_:FormationDefine = _loc3_.getFormationDefine(param1,param2);
         var _loc5_:Array = _loc4_.data;
         var _loc6_:int = 0;
         while(_loc6_ < 9)
         {
            _loc8_ = this._mainPanel["img" + _loc6_];
            _loc8_.gotoAndStop(2);
            _loc6_++;
         }
         var _loc7_:int = 0;
         while(_loc7_ < _loc5_.length)
         {
            _loc9_ = int(_loc5_[_loc7_]);
            _loc10_ = this._mainPanel["img" + _loc9_];
            _loc10_.gotoAndStop(1);
            _loc7_++;
         }
      }
   }
}

