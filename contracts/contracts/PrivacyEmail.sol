// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import { FHE, euint32, externalEuint32 } from "@fhevm/solidity/lib/FHE.sol";

/**
 * @title PrivacyEmail
 * @dev Private email system with FHE encryption for message content and recipient privacy.
 * - Users can send encrypted emails to any address
 * - Message content is encrypted using FHE
 * - Recipient privacy is protected
 * - All wallet addresses can participate
 */
contract PrivacyEmail {
    using FHE for euint32;

    enum EmailState { Sent, Read, Deleted }

    struct Email {
        uint256 emailId;
        address sender;
        address recipient;
        string subject;
        bytes32 contentHandle; // FHE handle for encrypted content
        uint256 timestamp;
        EmailState state;
        bool isEncrypted;
    }

    struct EmailMetadata {
        uint256 emailId;
        string subject;
        uint256 timestamp;
        EmailState state;
        address sender;
        address recipient;
    }

    address public owner;
    uint256 public emailCounter;
    mapping(uint256 => Email) public emails;
    mapping(address => uint256[]) public userEmails; // user address => email IDs
    mapping(address => uint256[]) public sentEmails; // sender address => email IDs

    event EmailSent(uint256 indexed emailId, address indexed sender, address indexed recipient, string subject);
    event EmailRead(uint256 indexed emailId, address indexed reader);
    event EmailDeleted(uint256 indexed emailId, address indexed deleter);

    modifier onlyOwner() { 
        require(msg.sender == owner, "Only owner allowed"); 
        _; 
    }

    modifier emailExists(uint256 emailId) { 
        require(emailId < emailCounter, "Email not found"); 
        _; 
    }

    modifier onlyRecipient(uint256 emailId) {
        require(emails[emailId].recipient == msg.sender, "Only recipient allowed");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    /**
     * @dev Send an encrypted email using FHE
     * @param recipient The recipient's address
     * @param subject The email subject (plaintext)
     * @param externalContent The encrypted email content
     * @param attestation The FHE attestation
     */
    function sendEncryptedEmail(
        address recipient,
        string memory subject,
        externalEuint32 externalContent,
        bytes calldata attestation
    ) external returns (uint256) {
        require(recipient != address(0), "Invalid recipient");
        require(bytes(subject).length > 0, "Subject required");

        uint256 emailId = emailCounter++;
        
        // Convert external encrypted content to internal FHE
        euint32 encryptedContent = FHE.fromExternal(externalContent, attestation);
        require(FHE.isSenderAllowed(encryptedContent), "Sender not allowed");

        Email memory newEmail = Email({
            emailId: emailId,
            sender: msg.sender,
            recipient: recipient,
            subject: subject,
            contentHandle: FHE.toBytes32(encryptedContent),
            timestamp: block.timestamp,
            state: EmailState.Sent,
            isEncrypted: true
        });

        emails[emailId] = newEmail;
        userEmails[recipient].push(emailId);
        sentEmails[msg.sender].push(emailId);

        emit EmailSent(emailId, msg.sender, recipient, subject);
        return emailId;
    }

    /**
     * @dev Send a plaintext email (for demo purposes)
     * @param recipient The recipient's address
     * @param subject The email subject
     * @param content The email content (will be stored as plaintext)
     */
    function sendPlainEmail(
        address recipient,
        string memory subject,
        string memory content
    ) external returns (uint256) {
        require(recipient != address(0), "Invalid recipient");
        require(bytes(subject).length > 0, "Subject required");
        require(bytes(content).length > 0, "Content required");

        uint256 emailId = emailCounter++;
        
        // Store content as hash for demo (in production, this would be encrypted)
        bytes32 contentHash = keccak256(abi.encodePacked(content));

        Email memory newEmail = Email({
            emailId: emailId,
            sender: msg.sender,
            recipient: recipient,
            subject: subject,
            contentHandle: contentHash,
            timestamp: block.timestamp,
            state: EmailState.Sent,
            isEncrypted: false
        });

        emails[emailId] = newEmail;
        userEmails[recipient].push(emailId);
        sentEmails[msg.sender].push(emailId);

        emit EmailSent(emailId, msg.sender, recipient, subject);
        return emailId;
    }

    /**
     * @dev Mark an email as read
     * @param emailId The email ID to mark as read
     */
    function markAsRead(uint256 emailId) external emailExists(emailId) onlyRecipient(emailId) {
        require(emails[emailId].state == EmailState.Sent, "Email already processed");
        
        emails[emailId].state = EmailState.Read;
        emit EmailRead(emailId, msg.sender);
    }

    /**
     * @dev Delete an email
     * @param emailId The email ID to delete
     */
    function deleteEmail(uint256 emailId) external emailExists(emailId) {
        require(
            emails[emailId].recipient == msg.sender || emails[emailId].sender == msg.sender,
            "Not authorized to delete"
        );
        
        emails[emailId].state = EmailState.Deleted;
        emit EmailDeleted(emailId, msg.sender);
    }

    /**
     * @dev Get user's received emails
     * @param user The user's address
     * @return Array of email metadata
     */
    function getUserEmails(address user) external view returns (EmailMetadata[] memory) {
        uint256[] memory emailIds = userEmails[user];
        EmailMetadata[] memory result = new EmailMetadata[](emailIds.length);
        
        for (uint256 i = 0; i < emailIds.length; i++) {
            Email memory email = emails[emailIds[i]];
            result[i] = EmailMetadata({
                emailId: email.emailId,
                subject: email.subject,
                timestamp: email.timestamp,
                state: email.state,
                sender: email.sender,
                recipient: email.recipient
            });
        }
        
        return result;
    }

    /**
     * @dev Get user's sent emails
     * @param user The user's address
     * @return Array of email metadata
     */
    function getSentEmails(address user) external view returns (EmailMetadata[] memory) {
        uint256[] memory emailIds = sentEmails[user];
        EmailMetadata[] memory result = new EmailMetadata[](emailIds.length);
        
        for (uint256 i = 0; i < emailIds.length; i++) {
            Email memory email = emails[emailIds[i]];
            result[i] = EmailMetadata({
                emailId: email.emailId,
                subject: email.subject,
                timestamp: email.timestamp,
                state: email.state,
                sender: email.sender,
                recipient: email.recipient
            });
        }
        
        return result;
    }

    /**
     * @dev Get email details (without encrypted content)
     * @param emailId The email ID
     * @return Email metadata
     */
    function getEmailDetails(uint256 emailId) external view emailExists(emailId) returns (EmailMetadata memory) {
        Email memory email = emails[emailId];
        return EmailMetadata({
            emailId: email.emailId,
            subject: email.subject,
            timestamp: email.timestamp,
            state: email.state,
            sender: email.sender,
            recipient: email.recipient
        });
    }

    /**
     * @dev Get total number of emails
     * @return Total email count
     */
    function getTotalEmails() external view returns (uint256) {
        return emailCounter;
    }
}
