require 'unit_spec_helper'

describe Shoulda::Matchers::Independent::DelegateMethodMatcher do
  context 'with a class or module target' do
    let(:target_class) do
      Class.new do
        def self.deliver(address, tracked: false)
          "Delivered to #{address}#{' with tracking' if tracked}"
        end
      end
    end

    let(:target_module) do
      Module.new do
        def self.deliver(address)
          "Delivered to #{address}"
        end
      end
    end

    before do
      stub_const('DeliveryClass', target_class)
      stub_const('DeliveryModule', target_module)
    end

    it 'matches instance delegation to a class and restores the target method' do
      office = Class.new do
        delegate :deliver, to: DeliveryClass
      end.new

      expect(office).to delegate_method(:deliver).to(DeliveryClass).
        with_arguments('Main Street')
      expect(DeliveryClass.deliver('Main Street', tracked: true)).
        to eq 'Delivered to Main Street with tracking'
    end

    it 'matches private instance delegation to a module' do
      office = Class.new do
        delegate :deliver, to: DeliveryModule, private: true
      end.new

      expect(office).to delegate_method(:deliver).to(DeliveryModule).
        with_arguments('Main Street').with_private
    end

    it 'does not leave a local method behind after stubbing an inherited method' do
      stub_const('DeliverySubclass', Class.new(DeliveryClass))
      office = Class.new do
        delegate :deliver, to: DeliverySubclass
      end.new

      expect(office).to delegate_method(:deliver).to(DeliverySubclass).
        with_arguments('Main Street')
      expect(DeliverySubclass.method(:deliver).owner).
        to eq DeliveryClass.singleton_class
    end

    it 'rejects delegation to a different constant' do
      office = Class.new do
        delegate :deliver, to: DeliveryClass
      end.new

      expect(office).not_to delegate_method(:deliver).to(DeliveryModule).
        with_arguments('Main Street')
    end
  end
end
