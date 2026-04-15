// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract VehicleEscrow {
    // Estados del escrow
    enum EscrowState { Created, Funded, Confirmed, Released, Refunded }

    // Tipos de vehiculo
    enum VehicleType { Moto, Vehiculo, Camioneta }

    uint256 public constant ESCROW_DURATION = 7 days;

    // Estructura de cada escrow
    struct Escrow {
        address buyer;
        address seller;
        string  vehiclePlate;   // Placa del vehiculo
        string  vin;             // Numero VIN
        string  chassisNumber;   // Numero de chasis
        string  engineNumber;    // Numero de motor
        uint256 price;           // Precio en tokens COP
        EscrowState state;
        VehicleType vehicleType; // Moto, Vehiculo, Camioneta
        bool    isHeavyMachinery;// Maquinaria pesada
        uint48 createdAt;        // Timestamp de creacion
        uint48 expiresAt;        // Timestamp de expiracion
    }

    IERC20 public copToken;  // Referencia al token COP
    uint256 public escrowCount;
    mapping(uint256 => Escrow) public escrows;
    constructor(address _copToken) { copToken = IERC20(_copToken); }

    // Eventos
    event EscrowCreated(uint256 id, address buyer, address seller);
    event FundsDeposited(uint256 id, uint256 amount);
    event DeliveryConfirmed(uint256 id);
    event FundsReleased(uint256 id, address seller, uint256 amount);
    event Refunded(uint256 id, address buyer, uint256 amount);

    modifier onlyBuyer(uint256 _id) {
        require(msg.sender == escrows[_id].buyer, "Solo el comprador");
        _;
    }

    // Crear un nuevo escrow para un vehiculo
    function createEscrow(
        address _seller,
        string memory _vehiclePlate,
        string memory _vin,
        string memory _chassisNumber,
        string memory _engineNumber,
        uint256 _price,
        VehicleType _vehicleType,
        bool _isHeavyMachinery
    ) external returns (uint256) {
        require(_seller != msg.sender, "No puedes comprarte a ti mismo");
        require(_price > 0, "Precio debe ser > 0");
        uint256 id = escrowCount++;
        escrows[id] = Escrow({
            buyer: msg.sender,
            seller: _seller,
            vehiclePlate: _vehiclePlate,
            vin: _vin,
            chassisNumber: _chassisNumber,
            engineNumber: _engineNumber,
            price: _price,
            state: EscrowState.Created,
            vehicleType: _vehicleType,
            isHeavyMachinery: _isHeavyMachinery,
            createdAt: uint48(block.timestamp),
            expiresAt: uint48(block.timestamp + ESCROW_DURATION)
        });
        emit EscrowCreated(id, msg.sender, _seller);
        return id;
    }

    // El comprador deposita los tokens COP
    function depositFunds(uint256 _id) external onlyBuyer(_id){
        Escrow storage e = escrows[_id];
        //require(msg.sender == e.buyer, "Solo el comprador");
        require(e.state == EscrowState.Created, "Estado invalido");
        require(block.timestamp <= e.expiresAt, "Escrow expirado");

        copToken.transferFrom(msg.sender, address(this), e.price);
        e.state = EscrowState.Funded;
        emit FundsDeposited(_id, e.price);
    }

    // El comprador confirma que recibió el vehículo
    function confirmDelivery(uint256 _id) external onlyBuyer(_id){
        Escrow storage e = escrows[_id];
        //require(msg.sender == e.buyer, "Solo el comprador");
        require(e.state == EscrowState.Funded, "Debe estar fondeado");
        e.state = EscrowState.Confirmed;
        emit DeliveryConfirmed(_id);
    }

    // Libera fondos al vendedor (solo si confirmado)
    // Validar quien deberia ejecutar esta funcion
    function releaseFunds(uint256 _id) external {
        Escrow storage e = escrows[_id];
        require(e.state == EscrowState.Confirmed, "No confirmado");
        copToken.transfer(e.seller, e.price);
        e.state = EscrowState.Released;
        emit FundsReleased(_id, e.seller, e.price);
    }

    // Reembolso: solo si está fondeado y NO confirmado
    function refund(uint256 _id) external onlyBuyer(_id) {
        Escrow storage e = escrows[_id];
        //require(msg.sender == e.buyer, "Solo el comprador");
        require(e.state == EscrowState.Funded, "Solo si fondeado");
        copToken.transfer(e.buyer, e.price);
        e.state = EscrowState.Refunded;
        emit Refunded(_id, e.buyer, e.price);
    }

    // Crear una funcion update Escrow
}



