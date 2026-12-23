// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formation
{
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.rentpet.SystemRentPetType;
   import mmo.util.emulator.SpriteEmulator;
   
   public class FormationImageParams
   {
      
      private static var ID:int = 0;
      
      private var _id:int;
      
      private var _container:*;
      
      public var formation:FormationBase;
      
      private var _heroSkillContainer:* = null;
      
      public var isWithTips:Boolean = true;
      
      public var isShowHeroSkill:Boolean = true;
      
      public var isShowPsychicsSkill:Boolean = true;
      
      public var isShowTransformSkill:Boolean = true;
      
      public var isAddToImg:Boolean = false;
      
      public var isClearContainer:Boolean = false;
      
      public var isOnlyContainer:Boolean = false;
      
      public var containerScale:Number = 1;
      
      public var needHpGray:Boolean = false;
      
      public var needHpBar:Boolean = false;
      
      public var iconReversal:Boolean = false;
      
      public var myFormationId:int = -1;
      
      public var myFormationPlanId:int = -1;
      
      public var myFormationType:int = 0;
      
      public var isShowRentPet:Boolean = true;
      
      public var rentPetType:SystemRentPetType = SystemRentPetType.ALL;
      
      public var clickHandler:Function = null;
      
      public var renderHandler:Function = null;
      
      private var _containerProxy:SpriteEmulator;
      
      private var _heroSkillContainerProxy:SpriteEmulator;
      
      public function FormationImageParams()
      {
         super();
         this._id = ID++;
      }
      
      public function get container() : *
      {
         return this._container;
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function set container(param1:*) : void
      {
         this._container = param1;
      }
      
      public function get heroSkillContainer() : *
      {
         return this._heroSkillContainer;
      }
      
      public function set heroSkillContainer(param1:*) : void
      {
         this._heroSkillContainer = param1;
      }
      
      public function setMyCurFormationId() : void
      {
         var _loc1_:IFormationService = ServiceContainer.getService(IFormationService);
         this.myFormationId = _loc1_.getCurrentFormationId();
         this.myFormationPlanId = _loc1_.getCurrentFormationPlanId();
      }
      
      public function get container_G() : SpriteEmulator
      {
         if(this._containerProxy == null)
         {
            this._containerProxy = new SpriteEmulator(this.container);
         }
         return this._containerProxy;
      }
      
      public function get heroSkillContainer_G() : SpriteEmulator
      {
         if(this.heroSkillContainer != null && this._heroSkillContainerProxy == null)
         {
            this._heroSkillContainerProxy = new SpriteEmulator(this.heroSkillContainer);
         }
         return this._heroSkillContainerProxy;
      }
   }
}

